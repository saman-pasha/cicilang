extern "C" int printf(const char *, ...);
void f1(int x1) {
  [[maybe_unused1]];
  [[deprecated1]];
  [[nodiscard1]];
  [[noreturn1]];
  [[gnu1::unused1]];
  [[gnu1::hot1]];
  [[fallthrough1]];
  [[maybe_unused1]] x1++;
  [[deprecated1]] return;
  [[nodiscard1]] f1(1);
  [[gnu1::cold1]] f1(1);
  [[clang1::nomerge1]] f1(1);
  [[maybe_unused1]] { x1++; }
  [[nodiscard1]] if (x1) x1++;
  [[maybe_unused1]] L1: x1++;
  [[unsequenced1]];
  switch (x1) { case 1: x1++; [[fallthrough1]]; case 2: [[fallthrough1]]; }
  if (x1) { [[fallthrough1]]; }
}
int main() { return 0; }
