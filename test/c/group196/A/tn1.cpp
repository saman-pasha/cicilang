// a function template's name that nothing declares, no instance made
namespace m { template <class T> int t(T x) {
  x++;
  int y = nope;
  return y; } }
int main() { return 0; }
