_Thread_local int t = 4; _Thread_local int ta[3] = {1, 2, 3}; _Thread_local struct P { int x, y; } tp = {10, 20};
int bump(void) { return ++t + ta[1] + tp.y; }
int *where(void) { return &t; }
