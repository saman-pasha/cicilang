struct P { }; struct D { P operator==(int) const; }; struct G { double operator==(int) const; };
int main() { D d; d != 1;
  G g; g != 1;
  1 == g; }
