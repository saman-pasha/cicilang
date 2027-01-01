struct C5 { operator const char *() const; operator bool() const; };
template <class T> struct Vt { T t; };
template <class T> int f1(T, int &&); int f1(int &&, unsigned char);
int f2(int &&, int); int f3(double, int &&);
template <class T> int f4(T, const int &); template <class T> int f5(T, double); template <class T> int f6(T, const char *);
void t(Vt<int> vi, C5 c5) {
  f1(vi, c5);
  f2(c5, c5);
  f3(c5, c5);
  f4(vi, c5);
  f5(vi, c5);
  f6(vi, c5);
}
