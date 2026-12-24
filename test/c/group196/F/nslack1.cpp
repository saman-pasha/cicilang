int f(int) { return 1; }
int f(double) { return 2; }
int h(int) { return 3; }
int v = 4;
struct K { int a; };
template <class T> T t(T a) { return a; }
enum E { EA };
typedef int I;
namespace m { int z(int) { return 1; } int w = 5; }
namespace n { int k = 3; namespace o { int y = 2; } }
int main() {
  int a = n::f(3);
  int b = n::h(1);
  int c = n::v;
  int d = n::t(3);
  int e = n::EA;
  int g = n::z(1);
  int j = n::w;
  int l = n::o::f(1);
  int o = n::y;
  int p = n::k;
  int *q = &n::v;
  int r = sizeof(n::v);
  int s = ::n::v;
}
