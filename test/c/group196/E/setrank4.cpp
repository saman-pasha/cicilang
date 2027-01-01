struct A { template<class T> static int g(T, long) { return 2; }
 static int g(long, int) { return 1; } };
struct B { static int g(long, int) { return 1; }
 template<class T> static int g(T, long) { return 2; } };
struct C { static int g(int, long) { return 1; }
 template<class T> static int g(long, T) { return 2; } };
struct D { template<class T> static int g(long, T) { return 2; }
 static int g(int, long) { return 1; } };
struct E { static int g(long, int); 
 static int g(int, long);  };
struct F { static int g(int, long); 
 static int g(long, int);  };
int main() { A::g(1, 2); B::g(1, 2); C::g(1, 2); D::g(1, 2); E::g(1, 2); F::g(1, 2); D d; d.g(1, 2); B b; b.g(1, 2); E e; e.g(1, 2); F f; f.g(1, 2); }
