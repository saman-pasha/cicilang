// ... and the forms that no constructor takes, clang++'s words
struct Tr { Tr(int); }; struct No {}; struct Wr { Wr(Tr); }; struct W2 { W2(No); }; struct W3 { W3(Wr); };
int main() {
  Wr a = Wr(5);
  Wr f = 5;
  W2 g = W2(5);
  W2 h(5);
  W3 i = W3(5);
  W3 j(5);
  Wr k = Wr("a");
  return 0;
}
