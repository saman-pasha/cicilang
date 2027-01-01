template <class T> struct G { T a[2]; G(T k) : a{ k, 1, 2 } {} }; 
G<int> gi(3);
