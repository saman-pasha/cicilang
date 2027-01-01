struct L {
  template <class E> struct N { E e; };
};
int main() {
  L::N<char> c{'q'};
  return c.e - 'q'; }
