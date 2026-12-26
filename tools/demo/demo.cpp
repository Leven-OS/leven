// SPDX-License-Identifier: GPL-3.0-or-later
// Mirrors the headless KWin desktop to a Windows window (Okno.cs) and returns input
#include "fake-input.h"
#include "screens.h"
#include "zkde-screencast-unstable-v1.h"
#include <QCoreApplication>
#include <QProcess>
#include <QRandomGenerator>
#include <QSet>
#include <QSocketNotifier>
#include <arpa/inet.h>
#include <atomic>
#include <cstring>
#include <linux/input-event-codes.h>
#include <netinet/tcp.h>
#include <pipewire/pipewire.h>
#include <spa/param/video/format-utils.h>
#include <sys/socket.h>
#include <unistd.h>
#include <vector>
#include <wayland-client.h>

static wl_display *connection;
static org_kde_kwin_fake_input *input;
static zkde_screencast_unstable_v1 *recording;
static wl_output *screen;
static uint32_t node = 0;
static int window = -1;

static void found(void *, wl_registry *r, uint32_t id, const char *j, uint32_t v)
{
    if (!strcmp(j, org_kde_kwin_fake_input_interface.name))
        input = static_cast<org_kde_kwin_fake_input *>(wl_registry_bind(r, id, &org_kde_kwin_fake_input_interface, qMin(v, 4u)));
    else if (!strcmp(j, zkde_screencast_unstable_v1_interface.name))
        recording = static_cast<zkde_screencast_unstable_v1 *>(wl_registry_bind(r, id, &zkde_screencast_unstable_v1_interface, 1));
    else if (!strcmp(j, wl_output_interface.name) && !screen)
        screen = static_cast<wl_output *>(wl_registry_bind(r, id, &wl_output_interface, 1));
}
static const wl_registry_listener registry = {found, [](void *, wl_registry *, uint32_t) {}};

static bool send(const void *data, size_t n)
{
    auto *p = static_cast<const char *>(data);
    while (n) {
        const ssize_t k = send(window, p, n, MSG_NOSIGNAL);
        if (k <= 0)
            return false;
        p += k;
        n -= size_t(k);
    }
    return true;
}

class Picture
{
public:
    void format(int breadth, int tallness, bool swap)
    {
        s = breadth, v = tallness, rgb = swap;
        lastTime.assign(size_t(s) * v, 0);
        entire = true;
    }
    bool shot(const uint8_t *data, int step)
    {
        if (!s)
            return true;
        message.assign(4, 0);
        body.clear();
        constexpr int D = 64;
        for (int y = 0; y < v; y += D) {
            const int tall = qMin(D, v - y);
            int od = -1;
            for (int x = 0; x <= s; x += D) {
                const bool otherFailure = x < s && (entire || change(data, step, x, y, qMin(D, s - x), tall));
                if (otherFailure && od < 0)
                    od = x;
                if (od >= 0 && (!otherFailure || x + D >= s)) {
                    add(data, step, od, y, (otherFailure ? s : x) - od, tall);
                    od = -1;
                }
                if (x + D >= s)
                    break;
            }
        }
        entire = false;
        if (message.size() == 4)
            return true;
        message[0] = s, message[1] = v, message[2] = int32_t(message.size() / 4 - 1), message[3] = int32_t(body.size() * 4);
        return true;
    }
    bool sendOut() { return message.size() <= 4 || (send(message.data(), message.size() * 4) && send(body.data(), body.size() * 4)); }

private:
    bool change(const uint8_t *data, int step, int x, int y, int sir, int tall) const
    {
        for (int r = y; r < y + tall; ++r)
            if (memcmp(data + size_t(r) * step + x * 4, lastTime.data() + size_t(r) * s + x, sir * 4))
                return true;
        return false;
    }
    void add(const uint8_t *data, int step, int x, int y, int sir, int tall)
    {
        message.insert(message.end(), {x, y, sir, tall});
        const size_t beginning = body.size();
        body.resize(beginning + size_t(sir) * tall);
        for (int r = 0; r < tall; ++r) {
            auto *goal = body.data() + beginning + size_t(r) * sir;
            memcpy(lastTime.data() + size_t(y + r) * s + x, data + size_t(y + r) * step + x * 4, sir * 4);
            memcpy(goal, data + size_t(y + r) * step + x * 4, sir * 4);
            if (rgb)
                for (int i = 0; i < sir; ++i)
                    goal[i] = (goal[i] & 0xff00ff00) | (goal[i] & 0xff) << 16 | (goal[i] >> 16 & 0xff);
        }
    }
    int s = 0, v = 0;
    bool rgb = false, entire = true;
    std::vector<uint32_t> lastTime, body;
    std::vector<int32_t> message;
};

struct Stream {
    pw_stream *stream = nullptr;
    Picture image;
};

static void formatChange(void *d, uint32_t id, const spa_pod *p)
{
    auto *o = static_cast<Stream *>(d);
    spa_video_info_raw f{};
    if (!p || id != SPA_PARAM_Format || spa_format_video_raw_parse(p, &f) < 0)
        return;
    o->image.format(int(f.size.width), int(f.size.height), f.format == SPA_VIDEO_FORMAT_RGBx || f.format == SPA_VIDEO_FORMAT_RGBA);
    uint8_t memory[512];
    spa_pod_builder b = SPA_POD_BUILDER_INIT(memory, sizeof memory);
    const spa_pod *params[] = {static_cast<spa_pod *>(spa_pod_builder_add_object(&b, SPA_TYPE_OBJECT_ParamBuffers, SPA_PARAM_Buffers,
        SPA_PARAM_BUFFERS_buffers, SPA_POD_CHOICE_RANGE_Int(3, 2, 6), SPA_PARAM_BUFFERS_dataType, SPA_POD_CHOICE_FLAGS_Int((1 << SPA_DATA_MemFd) | (1 << SPA_DATA_MemPtr))))};
    pw_stream_update_params(o->stream, params, 1);
}

static void newShot(void *d)
{
    auto *o = static_cast<Stream *>(d);
    pw_buffer *b = nullptr;
    while (pw_buffer *following = pw_stream_dequeue_buffer(o->stream)) {
        if (b)
            pw_stream_queue_buffer(o->stream, b);
        b = following;
    }
    if (!b)
        return;
    const spa_data &data = b->buffer->datas[0];
    const bool valid = data.data && data.chunk->size && !(data.chunk->flags & SPA_CHUNK_FLAG_CORRUPTED);
    if (valid)
        o->image.shot(static_cast<uint8_t *>(data.data) + data.chunk->offset, data.chunk->stride);
    pw_stream_queue_buffer(o->stream, b);
    if (valid && !o->image.sendOut())
        QMetaObject::invokeMethod(qApp, &QCoreApplication::quit, Qt::QueuedConnection);
}

// Waits for the window; only the one we started knows the password
static int attachWindow(const QString &exe, const QString &mode, QProcess &process)
{
    const int s = socket(AF_INET, SOCK_STREAM, 0);
    sockaddr_in a{};
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    socklen_t n = sizeof a;
    if (bind(s, reinterpret_cast<sockaddr *>(&a), n) || listen(s, 1) || getsockname(s, reinterpret_cast<sockaddr *>(&a), &n))
        qFatal("Cannot open connection to the window");
    QByteArray secret(16, 0);
    QRandomGenerator::system()->fillRange(reinterpret_cast<quint32 *>(secret.data()), 4);
    process.setProcessChannelMode(QProcess::ForwardedChannels);
    process.start(exe, {QString::number(ntohs(a.sin_port)), QString::fromLatin1(secret.toHex()), mode, qEnvironmentVariableIsSet("MEASUREMENT") ? QStringLiteral("measurement") : QStringLiteral("-")});
    if (!process.waitForStarted())
        qFatal("Cannot start the Windows window: %s", qPrintable(process.errorString()));
    timeval t{20, 0};
    setsockopt(s, SOL_SOCKET, SO_RCVTIMEO, &t, sizeof t);
    for (;;) {
        const int k = accept(s, nullptr, nullptr);
        if (k < 0)
            qFatal("Windows window did not connect");
        timeval shorten{3, 0}, without{0, 0};
        setsockopt(k, SOL_SOCKET, SO_RCVTIMEO, &shorten, sizeof shorten);
        char arrived[16];
        if (recv(k, arrived, 16, MSG_WAITALL) == 16 && !memcmp(arrived, secret.constData(), 16)) {
            setsockopt(k, SOL_SOCKET, SO_RCVTIMEO, &without, sizeof without);
            const int single = 1, memory = 4 << 20;
            setsockopt(k, IPPROTO_TCP, TCP_NODELAY, &single, sizeof single);
            setsockopt(k, SOL_SOCKET, SO_SNDBUF, &memory, sizeof memory);
            close(s);
            return k;
        }
        close(k);
    }
}

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    if (argc < 3)
        return 2;
    connection = wl_display_connect(argv[1]);
    if (!connection)
        qFatal("Desktop is not running");
    wl_registry_add_listener(wl_display_get_registry(connection), &registry, nullptr);
    wl_display_roundtrip(connection);
    if (!input || !recording || !screen)
        qFatal("KWin did not allow screen or input");
    org_kde_kwin_fake_input_authenticate(input, "demo", "demo window");

    static const zkde_screencast_stream_unstable_v1_listener recordingListener = {
        .closed = [](void *, zkde_screencast_stream_unstable_v1 *) { QCoreApplication::quit(); },
        .created = [](void *, zkde_screencast_stream_unstable_v1 *, uint32_t n) { node = n; },
        .failed = [](void *, zkde_screencast_stream_unstable_v1 *, const char *c) { qFatal("No picture: %s", c); },
    };
    auto *n = zkde_screencast_unstable_v1_stream_output(recording, screen, ZKDE_SCREENCAST_UNSTABLE_V1_POINTER_HIDDEN);
    zkde_screencast_stream_unstable_v1_add_listener(n, &recordingListener, nullptr);
    while (!node)
        if (wl_display_dispatch(connection) < 0)
            qFatal("Connection to the desktop dropped");

    // Mouse arrives in image pixels, KWin wants desktop points
    double scaleFactor = 1;
    Screens screens(connection);
    const auto setScale = [&] {
        const auto s = screens.list();
        if (!s.isEmpty())
            scaleFactor = s.first().toMap().value(QStringLiteral("scaleFactor")).toInt() / 100.0;
    };
    QObject::connect(&screens, &Screens::changed, &app, setScale);
    setScale();
    // KWin does not know the custom screen mode at startup and runs it at 60 Hz
    for (const QVariant &s : screens.list())
        screens.setHighestFrequency(s.toMap().value(QStringLiteral("id")).toUInt());
    wl_display_flush(connection);

    QProcess process;
    window = attachWindow(QString::fromLocal8Bit(argv[2]), QString::fromLocal8Bit(argc > 3 ? argv[3] : "whole_word"), process);

    pw_init(nullptr, nullptr);
    Stream stream;
    pw_thread_loop *thread_loop = pw_thread_loop_new("image", nullptr);
    static const pw_stream_events events = {.version = PW_VERSION_STREAM_EVENTS, .param_changed = formatChange, .process = newShot};
    pw_thread_loop_lock(thread_loop);
    stream.stream = pw_stream_new_simple(pw_thread_loop_get_loop(thread_loop), "demo",
        pw_properties_new(PW_KEY_MEDIA_TYPE, "Video", PW_KEY_MEDIA_CATEGORY, "Capture", PW_KEY_MEDIA_ROLE, "Screen", nullptr), &events, &stream);
    uint8_t memory[1024];
    spa_pod_builder b = SPA_POD_BUILDER_INIT(memory, sizeof memory);
    const spa_rectangle best{1, 1}, defaultExtent{1920, 1080}, max{16384, 16384};
    // No limit, otherwise KWin waits an extra tick after each frame and half are lost
    const spa_fraction without{0, 1};
    const spa_pod *params[] = {static_cast<spa_pod *>(spa_pod_builder_add_object(&b, SPA_TYPE_OBJECT_Format, SPA_PARAM_EnumFormat,
        SPA_FORMAT_mediaType, SPA_POD_Id(SPA_MEDIA_TYPE_video), SPA_FORMAT_mediaSubtype, SPA_POD_Id(SPA_MEDIA_SUBTYPE_raw),
        SPA_FORMAT_VIDEO_format, SPA_POD_CHOICE_ENUM_Id(5, SPA_VIDEO_FORMAT_BGRx, SPA_VIDEO_FORMAT_BGRx, SPA_VIDEO_FORMAT_BGRA, SPA_VIDEO_FORMAT_RGBx, SPA_VIDEO_FORMAT_RGBA),
        SPA_FORMAT_VIDEO_size, SPA_POD_CHOICE_RANGE_Rectangle(&defaultExtent, &best, &max),
        SPA_FORMAT_VIDEO_framerate, SPA_POD_Fraction(&without), SPA_FORMAT_VIDEO_maxFramerate, SPA_POD_Fraction(&without)))};
    if (pw_stream_connect(stream.stream, PW_DIRECTION_INPUT, node, pw_stream_flags(PW_STREAM_FLAG_AUTOCONNECT | PW_STREAM_FLAG_MAP_BUFFERS), params, 1) < 0)
        qFatal("Cannot connect the picture");
    pw_thread_loop_unlock(thread_loop);
    pw_thread_loop_start(thread_loop);

    QSocketNotifier fromKwin(wl_display_get_fd(connection), QSocketNotifier::Read);
    QObject::connect(&fromKwin, &QSocketNotifier::activated, &app, [] {
        if (wl_display_dispatch(connection) < 0)
            QCoreApplication::quit();
    });

    QSet<uint32_t> held;
    QByteArray receiving;
    QSocketNotifier fromWindow(window, QSocketNotifier::Read);
    // Message type + 3 numbers: 1 mouse x y | 2 button | 3 wheel | 4 key | 5 focus lost
    QObject::connect(&fromWindow, &QSocketNotifier::activated, &app, [&] {
        char block[4096];
        const ssize_t k = recv(window, block, sizeof block, MSG_DONTWAIT);
        if (k == 0 || (k < 0 && errno != EAGAIN && errno != EINTR))
            return QCoreApplication::quit();
        if (k > 0)
            receiving.append(block, k);
        int32_t z[4];
        while (receiving.size() >= int(sizeof z)) {
            memcpy(z, receiving.constData(), sizeof z);
            receiving.remove(0, sizeof z);
            if (z[0] == 1)
                org_kde_kwin_fake_input_pointer_motion_absolute(input, wl_fixed_from_double(z[1] / scaleFactor), wl_fixed_from_double(z[2] / scaleFactor));
            else if (z[0] == 2)
                org_kde_kwin_fake_input_button(input, uint32_t(z[1]), uint32_t(z[2]));
            else if (z[0] == 3)
                org_kde_kwin_fake_input_axis(input, uint32_t(z[1]), wl_fixed_from_double(z[2] / 8.0));
            else if (z[0] == 4) {
                // Windows keeps the Meta key, right Ctrl stands in for it
                const uint32_t code = z[1] == KEY_RIGHTCTRL ? KEY_LEFTMETA : uint32_t(z[1]);
                if (z[2])
                    held.insert(code);
                if (z[2] || held.remove(code))
                    org_kde_kwin_fake_input_keyboard_key(input, code, uint32_t(z[2]));
            } else if (z[0] == 5) {
                for (uint32_t code : std::as_const(held))
                    org_kde_kwin_fake_input_keyboard_key(input, code, 0);
                held.clear();
            }
        }
        wl_display_flush(connection);
    });
    const int result = app.exec();
    shutdown(window, SHUT_RDWR);
    pw_thread_loop_stop(thread_loop);
    process.waitForFinished(2000);
    return result;
}
