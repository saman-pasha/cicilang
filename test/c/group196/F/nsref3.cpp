struct P { int x; long y; }; P mk(); static P &x = mk(); static auto &y = mk(); auto &z = mk();
