// the words of a block's class's member functions and of a closure's body, where they stand (1.6.214)
int g() {
  char e = 500;
  struct R {
    int m() { char c = 300; return 1; } };
  char d = 400;
  auto l = [](int a) {
    char f = 600; return a; };
  char h = 700;
  return 1;
}
