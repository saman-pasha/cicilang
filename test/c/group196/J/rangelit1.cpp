extern "C" int printf(const char *, ...);
struct S { int a, b; };
int main() {
  int n = 0;
  for (char c : "ab") n += c;
  for (auto c : "xyz") n++;
  for (const char &c : "q") n += c;
  if (int a = 1; int b = a + 1) n += b;
  if (int a = 1; auto b = a) n += b; else n--;
  switch (int k = 2; int m = k) { case 2: n += m; }
  if (S s = { 1, 2 }; auto *p = &s) n += p->b;
  printf("%d\n", n);
}
int g() {
  int n = 0;
  for (auto c : L"abc") n += c;
  for (auto &c : u8"ab") n += c;
  for (int c : ("ab" "cd")) n += c;
  for (int k = 0; char c : "ab") k++, n += c * k;
  return n;
}
