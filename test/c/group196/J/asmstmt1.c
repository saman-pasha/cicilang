// the faults of an asm statement (1.6.218; clang's ParseAsmStatement): each with its word at its token, the statement left out to its `)' or `;', and the function's other errors
void f1(int x) {
  asm int x;
  int y = "a"; }
void f2(int x) {
  __asm__ x;
  int y = "a"; }
void f3(int x) {
  asm volatile x;
  int y = "a"; }
void f4(int x) {
  asm;
  int y = "a"; }
void f5(int x) {
  asm goto 3;
  int y = "a"; }
void f6(int x) {
  asm const ("");
  int y = "a"; }
void f7(int x) {
  asm "nop";
  int y = "a"; }
void f8(int x) {
  register int r asm "x";
  int y = "a"; }
void f9(int x) {
  if (x) asm int z;
  else asm;
  int y = "a"; }
void f10(int x) {
  asm(3);
  int y = "a"; }
void f11(int x) {
  __asm__("nop" 3);
  int y = "a"; }
void f12(int x) {
  __asm__("nop" : 3);
  int y = "a"; }
void f13(int x) {
  __asm__("nop" : "=r");
  int y = "a"; }
void f14(int x) {
  __asm__("nop" : "=r" x);
  int y = "a"; }
void f15(int x) {
  __asm__("nop" : : "r"(x) : 3);
  int y = "a"; }
void f16(int x) {
  __asm__("nop" : : "r"(x), );
  int y = "a"; }
void f17(int x) {
  __asm__(L"nop");
  int y = "a"; }
void f18(int x) {
  __asm__();
  int y = "a"; }
void f19(int x) {
  if (x) __asm__(x); else x = 1;
  int y = "a"; }
void f20(int x) {
  l: __asm__(x);
  int y = "a"; }
void f21(int x) {
  __asm__ volatile(x);
  int y = "a"; }
void f22(int x) {
  __asm__("nop" : "=r"(x) : "0"(x) : "cc", 3);
  int y = "a"; }
void f23(int x) {
  __asm__("nop" : "=r"(x) : "0"(x) : "cc" : 3);
  int y = "a"; }
void f24(int x) {
  __asm__("nop" : [a] "=r"(x) : [3] "0"(x));
  int y = "a"; }
void f25(int x) {
  __asm__("nop" : [a] "=r"(x) : [b "0"(x));
  int y = "a"; }
void f26(int x) {
  __asm__("nop" : "=r"(x) 3);
  int y = "a"; }
void f27(int x) {
  __asm__("nop", "nop");
  int y = "a"; }
void f28(int x) {
  __asm__("nop" : L"=r"(x));
  int y = "a"; }
void f29(int x) {
  __asm__(3) int z = "c";
  int y = "a"; }
void f30(int x) {
  __asm__("nop" : "=r"(x) : "0"(x) : 3 : "cc");
  int y = "a"; }
void f31(int x) {
  asm(,);
  int y = "a"; }
void f32(int x) {
  asm(
    "nop"
    : "=r"
    : "r" x);
  int y = "a"; }
void f33(int x) {
  __asm__("nop" : : : "cc", );
  int y = "a"; }
void f34(int x) {
  __asm__("nop" : : : , "cc");
  int y = "a"; }
void f35(int x) {
  asm goto("nop" : : : : k, 3);
  k: ;
  int y = "a"; }
void f36(int x) {
  asm(u8"nop");
  int y = "a"; }
int g1(int *p) { __asm__("" : "+m"(*p)) }
int g2(int *p) { __asm__ volatile("nop") *p = 0; return *p }
int g3(int *p) { asm(3); return *p }
int g4(int *p) { if (*p) __asm__("nop") else *p = 1; do __asm__("nop"); while (0); return 0; }
int g5(int *p) { __asm__("nop"
  ) return "a"; }
