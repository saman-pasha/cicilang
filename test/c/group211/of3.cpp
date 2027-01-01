extern "C" int printf(const char *, ...);
int main() {
  enum E : char { A };
  E a[3] = { };
  printf("%d\n", (int) sizeof(a));
}
