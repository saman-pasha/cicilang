[[deprecated]] int df();
int dg() __attribute__((deprecated("dg")));
[[deprecated("v")]] int dv;
namespace n { [[deprecated]] int nf(); [[deprecated]] int no; }
template <class T> [[deprecated("t")]] int tf(T t) { return 1; }
template <class T> struct [[deprecated("V")]] V { T x; };
int main() {
  int k = df();
  k += dg() + dv;
  k += n::nf() + n::no;
  return k;
}
