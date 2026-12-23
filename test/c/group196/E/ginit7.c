/* a static object's constant is held to its place's type (C17 6.7.9\/11) */
struct S { int a[2]; char *s; }; struct S t[2] = { { {1, 2}, "a" }, 3, 4, 5 };
int main(void) { return 0; }
