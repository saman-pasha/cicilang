// the errors of a sizeof's operand in a C++ object's initializer at file scope (1.6.196)
struct S { int x; } t[2];
int n = sizeof t["z"];
int k = sizeof(t[0].y);
int j = sizeof(t[0].x) + sizeof(t);
int main() { return 0; }
