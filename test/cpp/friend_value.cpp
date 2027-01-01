struct H { int v; friend int peek(const H &h); };
int (*early())(const H &) { return &peek; }
int peek(const H &h) { return h.v; }
