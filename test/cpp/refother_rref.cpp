struct S { int v; };
struct T { int w; };
int main() { T t{1}; S &&r = t; return r.v; }
