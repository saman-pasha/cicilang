struct S {
  int a;
  struct {
    int a;
    int b;
  };
  union {
    int c;
    int b;
  };
};
struct R {
  int x;
  union {
    int y;
    struct {
      int x;
      int z;
    };
  };
  int z;
};
struct Q {
  union {
    int x;
    struct {
      int x;
    };
  };
  int x;
};
struct P {
  int a; int a;
  int
    b;
  struct { struct { int q; }; int
     b; };
  int q;
};
int main(void) { return 0; }
