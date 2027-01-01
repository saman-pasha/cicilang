struct Q { }; struct P { P(int); };
struct E { static int g(long, Q); 
 static int g(int, Q); static int g(Q, int); };
struct F { static int g(int, Q); 
 static int g(long, Q); static int g(P, Q); };
struct G { static int g(long, Q); 
 int g(int, Q);  };
struct H { int g(int, Q); 
 static int g(long, Q);  };
struct I { int g(long, Q); 
 int g(int, Q); int g(P, Q); };
int main() { 
 E e; e.g(1, 2); E::g(1, 2);
 F f; f.g(1, 2); F::g(1, 2);
 G g; g.g(1, 2); G::g(1, 2);
 H h; h.g(1, 2); H::g(1, 2);
 I i; i.g(1, 2); 
}
