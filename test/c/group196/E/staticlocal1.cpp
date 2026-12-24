struct Q { struct { static const int x = 4; int z; } b; union { static int k; int w; }; };
struct { int y; static const int x = 4; } a;
typedef struct { static const int x = 4; } TD;
typedef union { static int s; int w; } TU;
template <class T> int tl() { struct loc { static int t; T u; }; return 0; }
struct OK { static int s; struct In { static int q; } i; }; int OK::s = 3; int OK::In::q = 4;
int main() {
  struct q { static int t; int u; };
  class r { public: static const int v = 2; };
  auto l = [] { struct w { static int z; }; return 1; };
  return a.y + OK::s + OK::In::q + l() + tl<int>();
}
