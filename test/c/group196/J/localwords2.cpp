// ... and beside errors (1.6.214)
int f() {
  int a = nosuch0;
  struct R {
    R() { nosuch1; }
    int m() { return nosuch2; } };
  return nosuch3;
}
int g() {
  struct R {
    R() : u(1) { }
    int m() { char c = 300; return 1; } };
  char d = 400;
  return nosuch4;
}
