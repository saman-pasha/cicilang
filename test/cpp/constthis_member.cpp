// A CONST MEMBER OF AN OBJECT THAT IS NO CONST (1.6.83): the member is const, and so is its this
struct S { int v; int get() { return v; } };
struct T { const S m; };
int main() { T t{}; return t.m.get(); }
