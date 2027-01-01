// the debug entries of C++'s classes, their members' access, tables and symbols, held to clang++'s by test/dies.awk
struct Fwd;
class Acc {
  int hidden = 1;
protected:
  long prot = 2;
public:
  char pub = 3;
  static int count;
  static int make(int k) { return k + 1; }
  explicit Acc(int h) : hidden(h) {}
  Acc(const Acc &o) : hidden(o.hidden + 1) {}
  ~Acc() { count++; }
  int get() const { return hidden; }
  int get(int k) { return hidden + k; }
  Acc &operator+=(const Acc &o) { hidden += o.hidden; return *this; }
  bool operator==(const Acc &o) const { return hidden == o.hidden; }
  int unused(double d) const;
  enum Kind { One, Two };
  Kind kd = Two;
private:
  void secret(volatile int *p) volatile;
  int bits : 5;
};
int Acc::count = 0;
int Acc::unused(double d) const { return (int)d; }
struct Base { int b; virtual int f() const = 0; virtual int g(int) { return 1; } };
class Der : public Base, private Acc { public: Der() : Acc(4) { b = 2; } int f() const override { return hidden2 + b; } virtual void h() {} private: int hidden2 = 5; Fwd *fw = nullptr; };
template <class T, int N, bool B> struct Arr { T d[N]; int size() const { return B ? N : 0; } };
template <int... Is> struct Seq { int k; int get() { return k + sizeof...(Is); } };
template <typename T, unsigned N> T addn(T a) { return a + N; }
template <class... Ts> int cnt(Ts... ts) { return sizeof...(Ts); }
namespace a { namespace b { enum class Col : unsigned char { R, G = 7 }; inline int hue(Col c) { return (int)c; } struct P { int x, y; }; } int mine = 2; } int mine = 5;
typedef int (Acc::*MF)(int); using Fn = int (*)(a::b::Col); int Acc::*pm;
int main() {
  Acc a(7), b(a); a += b; MF mf = &Acc::get; Fn fn = a::b::hue; Der d; Arr<double, 3, true> ar{{1.5, 2.5, 3.5}}; Seq<1, 2> sq{3}; const a::b::P p{1, 2}; auto &rp = p;
  int total = (a.*mf)(2) + fn(a::b::Col::G) + d.f() + ar.size() + sq.get() + addn<int, 5>(3) + cnt(1, 2.0) + rp.y + (a == b) + a::mine + mine;
  if (int q = total) total = q + 1;
  for (int i = 0; i < 2; i++) { int k = i; total += k; }
  try { throw 1; } catch (int e) { total += e; }
  return total == 0;
}
