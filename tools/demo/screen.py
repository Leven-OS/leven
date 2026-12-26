# Sets up KWin virtual screens to match the monitor. Args: config width height scale Hz [second]
import json, sys
file, breadth, tallness, scaleFactor, hz = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), float(sys.argv[4]), int(sys.argv[5])
mode = {'width': breadth, 'height': tallness, 'refreshRate': hz * 1000, 'flags': 8}
try:
    d = json.load(open(file))
    output = next(o for c in d if c['name'] == 'outputs' for o in c['data'] if o['connectorName'] == 'Virtual-0' and o['mode']['width'] == breadth and o['mode']['height'] == tallness)
except (OSError, ValueError, KeyError, StopIteration):
    output = {'connectorName': 'Virtual-0', 'scale': scaleFactor, 'transform': 'Normal'}
    d = [{'name': 'outputs', 'data': [output]}, {'name': 'setups', 'data': [{'lidClosed': False, 'outputs': [
        {'enabled': True, 'outputIndex': 0, 'position': {'x': 0, 'y': 0}, 'priority': 0, 'replicationSource': ''}]}]}]
output['customModes'], output['mode'] = [mode], mode
if len(sys.argv) > 9:
    s2, v2, m2, h2 = int(sys.argv[6]), int(sys.argv[7]), float(sys.argv[8]), int(sys.argv[9])
    r2 = {'width': s2, 'height': v2, 'refreshRate': h2 * 1000, 'flags': 8}
    outputs = next(c['data'] for c in d if c['name'] == 'outputs')
    outputs.append({'connectorName': 'Virtual-1', 'scale': m2, 'transform': 'Normal', 'customModes': [r2], 'mode': r2})
    next(c['data'] for c in d if c['name'] == 'setups')[0]['outputs'].append({'enabled': True, 'outputIndex': len(outputs) - 1,
        'position': {'x': round(breadth / scaleFactor), 'y': 0}, 'priority': 1, 'replicationSource': ''})
json.dump(d, open(file, 'w'))
