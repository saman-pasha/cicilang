struct Ag { int x; const int &c = 5; };
void f() {
  struct V {
    Ag g;
  };
  struct W : V {
    int y;
  };
  W w;
}
int main() { return 0; }
