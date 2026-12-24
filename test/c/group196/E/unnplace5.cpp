struct { int c; } obj;
const struct { int d; } obj2 = {1};
int main() { int x = obj; char *q = &obj; q = &obj2; obj2.d = 3; return 0; }
