int f() { return sizeof(gv); }
int gv;
int main() { return f() - 4; }
