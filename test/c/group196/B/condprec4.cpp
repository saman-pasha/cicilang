/* a stream-like operator over a truth value in a condition (1.6.196) */
struct S { bool operator+(int) const; S operator<<(bool) const; explicit operator bool() const; };
struct O { int v; O &operator<<(int) { return *this; } O &operator<<(bool) { return *this; } operator bool() const { return true; } };
struct Out { Out &operator<<(bool); Out &operator<<(const char *); operator bool() const; } out;
template <class T> int t(T x, bool b, int *p) { bool c = b; int a = 0;
  a += x + b ? 1 : 2;
  a += x << c ? 1 : 2;
  a += x + p ? 1 : 2;
  a += (x + b) ? 1 : 2;
  out << b ? 1 : 2;
  return a;
}
int main() {
  bool b = true; O o{1}; int k = 2;
  o << b ? 1 : 2;
  int a = o << !b ? 1 : 2;
  o << k ? 1 : 2;
  o << 1 << b ? 1 : 2;
  o << (k == 2) ? 1 : 2; o << b ? 3 : 4;
  out << b ? "yes" : "no";
  return t(1, b, &a) * 0;
}
