struct S {
  double d;
  S(long k) : d{k} {}
};
int main() { S s(3); return (int)s.d; }
