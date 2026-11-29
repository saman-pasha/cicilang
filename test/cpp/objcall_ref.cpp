struct S { int v; };
int main() {
  S s{1}; S &r = s;
  return r(2);
}
