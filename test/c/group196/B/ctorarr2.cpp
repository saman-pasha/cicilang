struct A { int a[2]; A(int k) : a{ k, 1, 2 } {} };
struct B { int b[2][2]; B(int k) : b{ { k, 1, 2 } } {} };
struct C { int a[2] = { nosuch, 1 }; int b = { nosuch3 }; };
struct D { int a[2]; D(int k) : a{ k, nosuch2 } {} };
