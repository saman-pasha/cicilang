struct S { int v; };
int main() {
  S s{1}; double d = 1.0;
  return (int)static_cast<decltype(d)>(s);
}
