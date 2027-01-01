int g(void)
{
  struct { int a;
    baz_t z; } v;
  return v.a;
}
int main(void) { return g(); }
