volatile struct S { int a; };
const struct T { int a; };
volatile enum E { e };
const volatile struct U { int a; };
_Atomic struct V { int a; };
int main(void) { return 0; }
