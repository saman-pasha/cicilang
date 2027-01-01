struct M { int k(const char (&)[2]) { return 1; } int k(const char (&)[3]) { return 3; } static int s(const char (&)[2]); static int s(const char (&)[3]); M(const char (&)[2]); M(const char (&)[3]); };
int f(const char (&)[2]); int f(const char (&)[3]); int g(int &); int g(long &);
int main() {
  M m("ab"); m.k("abc"); M::s("abc"); M n("abc"); f("abc"); g(3); m.k("a"); m.k("ab"); f("a"); const M &r = M("abcd");
  return 0;
}
