typedef int (^BT)(int);
int twice(BT b, int v) { return b(v); }
