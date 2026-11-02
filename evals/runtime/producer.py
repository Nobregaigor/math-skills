"""Concrete producer fixture; its answer still needs checking for each request."""

import json

a, b, c = 1e16, -1e16, 1.0
print(json.dumps({"candidate": 3, "increment": (255 + 1) % 256,
                  "reassociated": [(a + b) + c, a + (b + c)]}))
