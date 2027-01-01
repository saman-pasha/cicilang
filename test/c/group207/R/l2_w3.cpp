#include <initializer_list>
extern "C" int printf(const char *, ...);
int f1();
void a1() { if (int p1 = f1()) { int p1 = 1; }
  else {
    int p1 = 2; } }
void b1() { if (int p1 = f1()) { }
  else if (int p1 = f1()) {
    int p1 = 3; }
  else {
    int p1 = 4; } }
void c1() { if (int p1 = 1; f1()) {
    int p1 = 2; }
  for (int i1 : { 1 }) {
    int i1 = 2; }
  while (int q1 = f1()) {
    int q1 = 1; } }
void d1() { if (int p1 = 1; int q1 = f1())
    if (int p1 = 2; int q1 = p1) {
      int q1 = 4; } }
enum class E2 { A2, B2 }; enum class F2 { A2, B2 }; struct W2 { E2 v2; operator E2() const { return v2; } }; struct I2 { operator int() const { return 1; } };
int a2(W2 w2) { return w2 == F2::B2; }
int b2(W2 w2) { return w2 == 1; }
int c2(I2 i2) { return i2 == E2::A2; }
int d2(W2 w2) { return w2 + E2::A2; }
int main() { return 0; }
