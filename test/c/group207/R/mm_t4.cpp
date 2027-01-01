struct G { int a[2]; G(int k) : a{ k, 1, 2 } {} }; 
G gi(3);
template <class T> struct H { T a[2]; int b; H(T k) : a{ k, 1 }, b(2) { T q[2] = {k, 1, 2}; } }; 
H<int> hi(3);
template <class T> struct J { T a[2]; T b; J(T k) : a{ k, 1 }, b{k, 2} { } }; 
J<int> ji(3);
