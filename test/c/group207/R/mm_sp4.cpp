#include <compare>
int main() { bool t = true; int i = 1; auto r = i <=> i; bool b = (t <=> t) == 0; t <=> t; (void)(i <=> i);
  return i; }
