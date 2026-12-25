struct B { int a; }; struct S : B { int b; }; S s[] = {1, 2, 3, 4}; struct T { int a = 1; int b; }; T t[] = {1, 2, 3, 4};
int main() { return sizeof(s) / sizeof(S) * 10 + sizeof(t) / sizeof(T) - 22; }
