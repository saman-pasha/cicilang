extern "C" int printf(const char *, ...);
template <class T> T &&dv(); struct S { int k; }; int g(S); int gn(S) noexcept; template <int N> struct Tag { static const int v = N; }; //u
template <class W> Tag<1> a1(const W &); Tag<9> a1(...); template <class W> Tag<1> a2(const W &&); Tag<9> a2(...); template <class W> Tag<1> a3(W &); template <class W> Tag<2> a3(const W &); Tag<9> a3(...); template <class W> Tag<1> a4(W &&); template <class W> Tag<2> a4(const W &); Tag<9> a4(...); //u
template <class W> Tag<1> a5(const W *); Tag<9> a5(...); template <class W> Tag<1> a6(W); template <class W> Tag<2> a6(W *); Tag<9> a6(...); template <class W> Tag<1> a7(volatile W &); Tag<9> a7(...); template <class R, class A> Tag<1> a8(R (&)(A)); template <class W> Tag<2> a8(const W &); template <class R, class A> Tag<1> a9(R (*)(A)); template <class W> Tag<2> a9(const W &); //u
int main() { int x = 0; const int c = 1; int r[3]; const char s[4] = "abc";
  printf("0:%d ", decltype(a1(g))::v); //c
  printf("1:%d ", decltype(a2(g))::v); //c
  printf("2:%d ", decltype(a3(g))::v); //c
  printf("3:%d ", decltype(a4(g))::v); //c
  printf("4:%d ", decltype(a5(g))::v); //c
  printf("5:%d ", decltype(a6(g))::v); //c
  printf("6:%d ", decltype(a7(g))::v); //c
  printf("7:%d\n", decltype(a8(g))::v); //c
  printf("8:%d ", decltype(a9(g))::v); //c
  printf("9:%d ", decltype(a1(gn))::v); //c
  printf("10:%d ", decltype(a2(gn))::v); //c
  printf("11:%d ", decltype(a3(gn))::v); //c
  printf("12:%d ", decltype(a4(gn))::v); //c
  printf("13:%d ", decltype(a5(gn))::v); //c
  printf("14:%d ", decltype(a6(gn))::v); //c
  printf("15:%d\n", decltype(a7(gn))::v); //c
  printf("16:%d ", decltype(a8(gn))::v); //c
  printf("17:%d ", decltype(a9(gn))::v); //c
  printf("18:%d ", decltype(a1(&g))::v); //c
  printf("19:%d ", decltype(a2(&g))::v); //c
  printf("20:%d ", decltype(a3(&g))::v); //c
  printf("21:%d ", decltype(a4(&g))::v); //c
  printf("22:%d ", decltype(a5(&g))::v); //c
  printf("23:%d\n", decltype(a6(&g))::v); //c
  printf("24:%d ", decltype(a7(&g))::v); //c
  printf("25:%d ", decltype(a8(&g))::v); //c
  printf("26:%d ", decltype(a9(&g))::v); //c
  printf("27:%d ", decltype(a1(dv<int(S)>()))::v); //c
  printf("28:%d ", decltype(a2(dv<int(S)>()))::v); //c
  printf("29:%d ", decltype(a3(dv<int(S)>()))::v); //c
  printf("30:%d ", decltype(a4(dv<int(S)>()))::v); //c
  printf("31:%d\n", decltype(a5(dv<int(S)>()))::v); //c
  printf("32:%d ", decltype(a6(dv<int(S)>()))::v); //c
  printf("33:%d ", decltype(a7(dv<int(S)>()))::v); //c
  printf("34:%d ", decltype(a8(dv<int(S)>()))::v); //c
  printf("35:%d ", decltype(a9(dv<int(S)>()))::v); //c
  printf("36:%d ", decltype(a1(dv<int (&)(S)>()))::v); //c
  printf("37:%d ", decltype(a2(dv<int (&)(S)>()))::v); //c
  printf("38:%d ", decltype(a3(dv<int (&)(S)>()))::v); //c
  printf("39:%d\n", decltype(a4(dv<int (&)(S)>()))::v); //c
  printf("40:%d ", decltype(a5(dv<int (&)(S)>()))::v); //c
  printf("41:%d ", decltype(a6(dv<int (&)(S)>()))::v); //c
  printf("42:%d ", decltype(a7(dv<int (&)(S)>()))::v); //c
  printf("43:%d ", decltype(a8(dv<int (&)(S)>()))::v); //c
  printf("44:%d ", decltype(a9(dv<int (&)(S)>()))::v); //c
  printf("45:%d ", decltype(a1(dv<int (*)(S)>()))::v); //c
  printf("46:%d ", decltype(a2(dv<int (*)(S)>()))::v); //c
  printf("47:%d\n", decltype(a3(dv<int (*)(S)>()))::v); //c
  printf("48:%d ", decltype(a4(dv<int (*)(S)>()))::v); //c
  printf("49:%d ", decltype(a5(dv<int (*)(S)>()))::v); //c
  printf("50:%d ", decltype(a6(dv<int (*)(S)>()))::v); //c
  printf("51:%d ", decltype(a7(dv<int (*)(S)>()))::v); //c
  printf("52:%d ", decltype(a8(dv<int (*)(S)>()))::v); //c
  printf("53:%d ", decltype(a9(dv<int (*)(S)>()))::v); //c
  printf("54:%d ", decltype(a1(x))::v); //c
  printf("55:%d\n", decltype(a2(x))::v); //c
  printf("56:%d ", decltype(a3(x))::v); //c
  printf("57:%d ", decltype(a4(x))::v); //c
  printf("58:%d ", decltype(a5(x))::v); //c
  printf("59:%d ", decltype(a6(x))::v); //c
  printf("60:%d ", decltype(a7(x))::v); //c
  printf("61:%d ", decltype(a8(x))::v); //c
  printf("62:%d ", decltype(a9(x))::v); //c
  printf("63:%d\n", decltype(a1(c))::v); //c
  printf("64:%d ", decltype(a2(c))::v); //c
  printf("65:%d ", decltype(a3(c))::v); //c
  printf("66:%d ", decltype(a4(c))::v); //c
  printf("67:%d ", decltype(a5(c))::v); //c
  printf("68:%d ", decltype(a6(c))::v); //c
  printf("69:%d ", decltype(a7(c))::v); //c
  printf("70:%d ", decltype(a8(c))::v); //c
  printf("71:%d\n", decltype(a9(c))::v); //c
  printf("72:%d ", decltype(a1(r))::v); //c
  printf("73:%d ", decltype(a2(r))::v); //c
  printf("74:%d ", decltype(a3(r))::v); //c
  printf("75:%d ", decltype(a4(r))::v); //c
  printf("76:%d ", decltype(a5(r))::v); //c
  printf("77:%d ", decltype(a6(r))::v); //c
  printf("78:%d ", decltype(a7(r))::v); //c
  printf("79:%d\n", decltype(a8(r))::v); //c
  printf("80:%d ", decltype(a9(r))::v); //c
  printf("81:%d ", decltype(a1(s))::v); //c
  printf("82:%d ", decltype(a2(s))::v); //c
  printf("83:%d ", decltype(a3(s))::v); //c
  printf("84:%d ", decltype(a4(s))::v); //c
  printf("85:%d ", decltype(a5(s))::v); //c
  printf("86:%d ", decltype(a6(s))::v); //c
  printf("87:%d\n", decltype(a7(s))::v); //c
  printf("88:%d ", decltype(a8(s))::v); //c
  printf("89:%d ", decltype(a9(s))::v); //c
  printf("90:%d ", decltype(a1("ab"))::v); //c
  printf("91:%d ", decltype(a2("ab"))::v); //c
  printf("92:%d ", decltype(a3("ab"))::v); //c
  printf("93:%d ", decltype(a4("ab"))::v); //c
  printf("94:%d ", decltype(a5("ab"))::v); //c
  printf("95:%d\n", decltype(a6("ab"))::v); //c
  printf("96:%d ", decltype(a7("ab"))::v); //c
  printf("97:%d ", decltype(a8("ab"))::v); //c
  printf("98:%d ", decltype(a9("ab"))::v); //c
  printf("99:%d ", decltype(a1(1))::v); //c
  printf("100:%d ", decltype(a2(1))::v); //c
  printf("101:%d ", decltype(a3(1))::v); //c
  printf("102:%d ", decltype(a4(1))::v); //c
  printf("103:%d\n", decltype(a5(1))::v); //c
  printf("104:%d ", decltype(a6(1))::v); //c
  printf("105:%d ", decltype(a7(1))::v); //c
  printf("106:%d ", decltype(a8(1))::v); //c
  printf("107:%d ", decltype(a9(1))::v); //c
  return 0; }
