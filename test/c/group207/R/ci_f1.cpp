#include <iostream>
struct N {};
int f();
int main() {
  std::istream &i = std::cin;
  i >> 5;
  i >> f();
  std::ostream &o = std::cerr;
  o << N();
  return 0; }
