// lists that no constructor of the class takes, or one that narrows
struct K3 { K3(unsigned *); K3(int, int); };
struct K4 { K4(int, int); };
struct K5 { explicit K5(int, int); };
struct K6 { template <class T> K6(T *); K6(int, int); };
struct H { K4 l; K6 n; H() : l({1, 2, 3}), n({1, 2.5}) {} };
struct H2 { K4 l; H2() : l{{1, 2}} {} };
K4 g({1, 5.5});
void t() {
  K5 b({1, 2});
  K4 c({1, 2, 3});
  new K4({1, 2, 3});
  K4 d({1, 2.5}); K4({1, 3.5}); K6 e({1, 4.5});
}
