struct Out {
  class In;
  struct User {
    In v;
  };
  class In {
  public:
    int v = 4;
  };
};
struct R {
  struct S;
};
struct V {
  R::S s;
};
struct Entry;
struct M {
  struct Entry { int a; };
  struct N { Entry e; };
};
struct K {
  Entry e;
};
int main() { }
