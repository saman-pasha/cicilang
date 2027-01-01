struct S { int a; };
int main() {
  unsigned x = 5; S s = {1};
  x = __builtin_bswap32(s);
  x = __builtin_rotateleft32(x, S{2});
  return (int)x;
}
