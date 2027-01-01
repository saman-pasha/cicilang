// a plain class's member template's
struct Plain {
  int g;
  template <class U> U f(U u) { return u + g + worse; }
};
int main() { return 0; }
