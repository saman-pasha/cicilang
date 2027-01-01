struct P { const int c; int d; };
template <class T> T mk() { return T(); }
int main() {
  return mk<P>().d;
}
