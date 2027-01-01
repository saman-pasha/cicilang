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
struct G { static int g(long, int); 
 int g(int, long);  };
struct H { int g(int, long); 
 static int g(long, int);  };
struct I { int g(long, int); 
 int g(int, long);  };
struct J { int g(int, long); 
 int g(long, int);  };
struct K { static int g(long, int, int); 
 static int g(int, long, int); static int g(int, int, long);  };
int main() { 
 A a; a.g(1, 2); B b; b.g(1, 2);
 C c; c.g(1, 2); D d; d.g(1, 2); 
 E e; e.g(1, 2); F f; f.g(1, 2);
 G g; g.g(1, 2); H h; h.g(1, 2);
 I i; i.g(1, 2); J j; j.g(1, 2);
 K k; k.g(1, 2, 3); K::g(1, 2, 3); }
