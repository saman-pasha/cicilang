// an explicit specialization after its instance is made, a second one, a second explicit instantiation, and one that a specialization leaves without effect (1.6.214)
template <class T> int f(T t) { return 1; }
template int f<int>(int);
template int f<int>(int);
template int f(int);
template <> int f<int>(int a) { return 2; }
template <> int f<long>(long a) { return 2; }
template int f<long>(long);
template <> int f<long>(long a) { return 3; }
int k = f('a');
template <> int f<char>(char a) { return 2; }
int g() { return f(1.5); }
template <> int f<double>(double);
template <class T> struct B { T v; int g() { return 1; } int h() { return 2; } };
template struct B<int>;
template struct B<int>;
template struct B<signed char>;
template <> struct B<signed char> { int k; };
B<long> b;
template <> struct B<long> { int k; };
template <> struct B<char> { int k; };
template struct B<char>;
template <> struct B<char> { int k; };
struct C : B<short> { };
template <> struct B<short> { int k; };
struct D { B<float> m; };
template <> struct B<float> { int k; };
int kg = B<double>().g();
template <> int B<double>::g() { return 2; }
template <> int B<double>::h() { return 2; }
template <> int B<double>::h() { return 3; }
template int B<unsigned>::h();
template int B<unsigned>::h();
template <> int B<unsigned>::h() { return 4; }
template <int N> struct V { int v; };
const int two = 2;
V<two> v2;
template <> struct V<2> { int k; };
template <class T> T w = 1;
template int w<int>;
template int w<int>;
int kw = w<long>;
template <> long w<long> = 2;
template <> char w<char> = 2;
template <> char w<char> = 3;
template long w<short>;
template int nosuch<int>;
extern template int nofn<int>(int);
namespace n {
  template <class T> struct M { T v; };
  M<int> m;
  template <> struct M<int> { int k; };
}
int main() { return 0; }
