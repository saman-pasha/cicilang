extern "C" int printf(const char *, ...);
struct C0_1 { int c0_x1 = 10; virtual ~C0_1() { printf("~C0 "); } C0_1() { printf("C0 "); } };
struct C1_1 : virtual C0_1 { int c1_x1 = 11; int f1(int a1 = 1) { printf("C1::f(%d) ", c1_x1); return 12; } virtual int h1(int a1 = 1) { printf("C1::h(%d) ", c1_x1); return 14; } ~C1_1() { printf("~C1 "); } C1_1() { printf("C1 "); } };
struct C2_1 : virtual C1_1 { int c2_x1 = 12; int g1(int a1 = 2) const { printf("C2::g(%d) ", c2_x1); return 23; } int h1(int a1 = 2) { printf("C2::h(%d) ", c2_x1); return 24; } virtual ~C2_1() { printf("~C2 "); } C2_1() { printf("C2 "); } };
struct C3_1 : C1_1 { int c3_x1 = 13; virtual int h1(int a1 = 3) { printf("C3::h(%d) ", c3_x1); return 34; } virtual ~C3_1() { printf("~C3 "); } C3_1() { printf("C3 "); } };
struct C4_1 : C3_1 { int c4_x1 = 14; virtual int f1(int a1 = 4) { printf("C4::f(%d) ", c4_x1); return 42; } virtual int h1(int a1 = 4) { printf("C4::h(%d) ", c4_x1); return 44; } virtual ~C4_1() { printf("~C4 "); } C4_1() { printf("C4 "); } };
struct C5_1 : virtual C3_1 { int c5_x1 = 15; virtual int f1(int a1 = 5) { printf("C5::f(%d) ", c5_x1); return 52; } virtual int g1(int a1 = 5) const { printf("C5::g(%d) ", c5_x1); return 53; } ~C5_1() { printf("~C5 "); } C5_1() { printf("C5 "); } };
struct C6_1 : virtual C2_1, C4_1 { int c6_x1 = 16; virtual int f1(int a1 = 6) { printf("C6::f(%d) ", c6_x1); return 62; } virtual int g1(int a1 = 6) const { printf("C6::g(%d) ", c6_x1); return 63; } virtual ~C6_1() { printf("~C6 "); } C6_1() { printf("C6 "); } };
template <class T1> concept HF1 = requires(T1 &t1) { t1.f1(); }; template <class T1> concept HG1 = requires(const T1 &t1) { t1.g1(); }; template <class T1> concept HH1 = requires(T1 &t1) { t1.h1(); };
template <class T1> void call1(const char *n1, T1 &t1) { printf("%s: ", n1); if constexpr (HF1<T1>) printf("%d ", t1.f1()); if constexpr (HG1<T1>) printf("%d ", t1.g1(7)); if constexpr (HH1<T1>) printf("%d ", t1.h1()); printf("%d\n", (int)sizeof(T1)); }
template <class B1, class D1> void up1(const char *n1, D1 &d1) { if constexpr (__is_convertible_to(D1 *, B1 *)) { B1 *b1 = &d1; printf("%ld ", (long)((char *)b1 - (char *)&d1)); call1<B1>(n1, *b1); if constexpr (__is_polymorphic(B1)) { printf("dc %d %d ", dynamic_cast<D1 *>(b1) == &d1, (int)((char *)dynamic_cast<void *>(b1) - (char *)&d1)); if constexpr (requires { static_cast<D1 *>(b1); }) printf("sc %d", static_cast<D1 *>(b1) == &d1); printf("\n"); } } }
template <class D1> void news1() {}
int go1() {
  { C0_1 o1; printf("\n"); call1("C0", o1); const C0_1 &cr1 = o1; (void)cr1; printf("~ "); } printf("\n");
  { C1_1 o1; printf("\n"); call1("C1", o1); up1<C0_1>("C0 in C1", o1); const C1_1 &cr1 = o1; (void)cr1; printf("~ "); } printf("\n");
  { C2_1 o1; printf("\n"); call1("C2", o1); up1<C0_1>("C0 in C2", o1); up1<C1_1>("C1 in C2", o1); const C2_1 &cr1 = o1; (void)cr1; printf("~ "); } printf("\n");
  { C3_1 o1; printf("\n"); call1("C3", o1); up1<C0_1>("C0 in C3", o1); up1<C1_1>("C1 in C3", o1); const C3_1 &cr1 = o1; (void)cr1; printf("~ "); } printf("\n");
  { C4_1 o1; printf("\n"); call1("C4", o1); up1<C0_1>("C0 in C4", o1); up1<C1_1>("C1 in C4", o1); up1<C3_1>("C3 in C4", o1); const C4_1 &cr1 = o1; (void)cr1; printf("~ "); } printf("\n");
  { C5_1 o1; printf("\n"); call1("C5", o1); up1<C0_1>("C0 in C5", o1); up1<C1_1>("C1 in C5", o1); up1<C3_1>("C3 in C5", o1); const C5_1 &cr1 = o1; (void)cr1; printf("~ "); } printf("\n");
  { C6_1 o1; printf("\n"); call1("C6", o1); up1<C0_1>("C0 in C6", o1); up1<C1_1>("C1 in C6", o1); up1<C2_1>("C2 in C6", o1); up1<C3_1>("C3 in C6", o1); up1<C4_1>("C4 in C6", o1); const C6_1 &cr1 = o1; (void)cr1; printf("~ "); } printf("\n");
  if constexpr (__is_convertible_to(C1_1 *, C0_1 *)) { C0_1 *p1 = new C1_1; printf("| "); delete p1; printf("\n"); }
  if constexpr (__is_convertible_to(C2_1 *, C0_1 *)) { C0_1 *p1 = new C2_1; printf("| "); delete p1; printf("\n"); }
  if constexpr (__is_convertible_to(C3_1 *, C0_1 *)) { C0_1 *p1 = new C3_1; printf("| "); delete p1; printf("\n"); }
  if constexpr (__is_convertible_to(C4_1 *, C3_1 *)) { C3_1 *p1 = new C4_1; printf("| "); delete p1; printf("\n"); }
  if constexpr (__is_convertible_to(C5_1 *, C0_1 *)) { C0_1 *p1 = new C5_1; printf("| "); delete p1; printf("\n"); }
  if constexpr (__is_convertible_to(C6_1 *, C3_1 *)) { C3_1 *p1 = new C6_1; printf("| "); delete p1; printf("\n"); } return 0; }
struct C0_2 { int c0_x2 = 10; int f2(int a2 = 0) { printf("C0::f(%d) ", c0_x2); return 2; } virtual int g2(int a2 = 0) const { printf("C0::g(%d) ", c0_x2); return 3; } virtual ~C0_2() { printf("~C0 "); } C0_2() { printf("C0 "); } };
struct C1_2 : C0_2 { int c1_x2 = 11; virtual int f2(int a2 = 1) { printf("C1::f(%d) ", c1_x2); return 12; } int h2(int a2 = 1) { printf("C1::h(%d) ", c1_x2); return 14; } virtual ~C1_2() { printf("~C1 "); } C1_2() { printf("C1 "); } };
struct C2_2 : C0_2 { int c2_x2 = 12; virtual int f2(int a2 = 2) { printf("C2::f(%d) ", c2_x2); return 22; } virtual int h2(int a2 = 2) { printf("C2::h(%d) ", c2_x2); return 24; } virtual ~C2_2() { printf("~C2 "); } C2_2() { printf("C2 "); } };
struct C3_2 : C1_2, C2_2 { int c3_x2 = 13; virtual int h2(int a2 = 3) { printf("C3::h(%d) ", c3_x2); return 34; } virtual ~C3_2() { printf("~C3 "); } C3_2() { printf("C3 "); } };
struct C4_2 : virtual C2_2 { int c4_x2 = 14; virtual int f2(int a2 = 4) { printf("C4::f(%d) ", c4_x2); return 42; } virtual int h2(int a2 = 4) { printf("C4::h(%d) ", c4_x2); return 44; } ~C4_2() { printf("~C4 "); } C4_2() { printf("C4 "); } };
struct C5_2 : virtual C4_2 { int c5_x2 = 15; virtual ~C5_2() { printf("~C5 "); } C5_2() { printf("C5 "); } };
struct C6_2 : C1_2, C4_2 { int c6_x2 = 16; virtual ~C6_2() { printf("~C6 "); } C6_2() { printf("C6 "); } };
template <class T2> concept HF2 = requires(T2 &t2) { t2.f2(); }; template <class T2> concept HG2 = requires(const T2 &t2) { t2.g2(); }; template <class T2> concept HH2 = requires(T2 &t2) { t2.h2(); };
template <class T2> void call2(const char *n2, T2 &t2) { printf("%s: ", n2); if constexpr (HF2<T2>) printf("%d ", t2.f2()); if constexpr (HG2<T2>) printf("%d ", t2.g2(7)); if constexpr (HH2<T2>) printf("%d ", t2.h2()); printf("%d\n", (int)sizeof(T2)); }
template <class B2, class D2> void up2(const char *n2, D2 &d2) { if constexpr (__is_convertible_to(D2 *, B2 *)) { B2 *b2 = &d2; printf("%ld ", (long)((char *)b2 - (char *)&d2)); call2<B2>(n2, *b2); if constexpr (__is_polymorphic(B2)) { printf("dc %d %d ", dynamic_cast<D2 *>(b2) == &d2, (int)((char *)dynamic_cast<void *>(b2) - (char *)&d2)); if constexpr (requires { static_cast<D2 *>(b2); }) printf("sc %d", static_cast<D2 *>(b2) == &d2); printf("\n"); } } }
template <class D2> void news2() {}
int go2() {
  { C0_2 o2; printf("\n"); call2("C0", o2); const C0_2 &cr2 = o2; (void)cr2; printf("~ "); } printf("\n");
  { C1_2 o2; printf("\n"); call2("C1", o2); up2<C0_2>("C0 in C1", o2); const C1_2 &cr2 = o2; (void)cr2; printf("~ "); } printf("\n");
  { C2_2 o2; printf("\n"); call2("C2", o2); up2<C0_2>("C0 in C2", o2); const C2_2 &cr2 = o2; (void)cr2; printf("~ "); } printf("\n");
  { C3_2 o2; printf("\n"); call2("C3", o2); up2<C0_2>("C0 in C3", o2); up2<C1_2>("C1 in C3", o2); up2<C2_2>("C2 in C3", o2); const C3_2 &cr2 = o2; (void)cr2; printf("~ "); } printf("\n");
  { C4_2 o2; printf("\n"); call2("C4", o2); up2<C0_2>("C0 in C4", o2); up2<C2_2>("C2 in C4", o2); const C4_2 &cr2 = o2; (void)cr2; printf("~ "); } printf("\n");
  { C5_2 o2; printf("\n"); call2("C5", o2); up2<C0_2>("C0 in C5", o2); up2<C2_2>("C2 in C5", o2); up2<C4_2>("C4 in C5", o2); const C5_2 &cr2 = o2; (void)cr2; printf("~ "); } printf("\n");
  { C6_2 o2; printf("\n"); call2("C6", o2); up2<C0_2>("C0 in C6", o2); up2<C1_2>("C1 in C6", o2); up2<C2_2>("C2 in C6", o2); up2<C4_2>("C4 in C6", o2); const C6_2 &cr2 = o2; (void)cr2; printf("~ "); } printf("\n");
  if constexpr (__is_convertible_to(C1_2 *, C0_2 *)) { C0_2 *p2 = new C1_2; printf("| "); delete p2; printf("\n"); }
  if constexpr (__is_convertible_to(C2_2 *, C0_2 *)) { C0_2 *p2 = new C2_2; printf("| "); delete p2; printf("\n"); }
  if constexpr (__is_convertible_to(C3_2 *, C2_2 *)) { C2_2 *p2 = new C3_2; printf("| "); delete p2; printf("\n"); }
  if constexpr (__is_convertible_to(C4_2 *, C2_2 *)) { C2_2 *p2 = new C4_2; printf("| "); delete p2; printf("\n"); }
  if constexpr (__is_convertible_to(C5_2 *, C4_2 *)) { C4_2 *p2 = new C5_2; printf("| "); delete p2; printf("\n"); }
  if constexpr (__is_convertible_to(C6_2 *, C2_2 *)) { C2_2 *p2 = new C6_2; printf("| "); delete p2; printf("\n"); } return 0; }
template <class T3> concept HF3 = requires(T3 &t3) { t3.f3(); }; template <class T3> concept HG3 = requires(const T3 &t3) { t3.g3(); }; template <class T3> concept HH3 = requires(T3 &t3) { t3.h3(); };
template <class B3, class D3> void in3(D3 *d3) { if constexpr (__is_convertible_to(D3 *, B3 *)) { B3 *b3 = d3; if constexpr (HF3<B3>) printf("%d ", b3->f3()); if constexpr (HG3<B3>) printf("%d ", b3->g3(7)); if constexpr (HH3<B3>) printf("%d ", b3->h3()); } }
struct C0_3 { int c0_x3 = 10; int g3(int a3 = 0) const { printf("C0::g(%d) ", c0_x3); return 3; } virtual int h3(int a3 = 0) { printf("C0::h(%d) ", c0_x3); return 4; } virtual ~C0_3() { printf("~C0 "); in3<C0_3>(this); } C0_3() { printf("C0 "); in3<C0_3>(this); } };
struct C1_3 : C0_3 { int c1_x3 = 11; virtual int f3(int a3 = 1) { printf("C1::f(%d) ", c1_x3); return 12; } virtual int h3(int a3 = 1) { printf("C1::h(%d) ", c1_x3); return 14; } ~C1_3() { printf("~C1 "); } C1_3() { printf("C1 "); in3<C0_3>(this); in3<C1_3>(this); } };
struct C2_3 : virtual C1_3 { int c2_x3 = 12; virtual int g3(int a3 = 2) const { printf("C2::g(%d) ", c2_x3); return 23; } virtual int h3(int a3 = 2) { printf("C2::h(%d) ", c2_x3); return 24; } virtual ~C2_3() { printf("~C2 "); in3<C0_3>(this); in3<C1_3>(this); in3<C2_3>(this); } C2_3() { printf("C2 "); in3<C0_3>(this); in3<C1_3>(this); in3<C2_3>(this); } };
struct C3_3 : C2_3 { int c3_x3 = 13; int g3(int a3 = 3) const { printf("C3::g(%d) ", c3_x3); return 33; } virtual int h3(int a3 = 3) { printf("C3::h(%d) ", c3_x3); return 34; } virtual ~C3_3() { printf("~C3 "); in3<C0_3>(this); in3<C1_3>(this); in3<C2_3>(this); in3<C3_3>(this); } C3_3() { printf("C3 "); in3<C0_3>(this); in3<C1_3>(this); in3<C2_3>(this); in3<C3_3>(this); } };
struct C4_3 : C1_3 { int c4_x3 = 14; virtual ~C4_3() { printf("~C4 "); } C4_3() { printf("C4 "); in3<C0_3>(this); in3<C1_3>(this); in3<C4_3>(this); } };
template <class T3> void call3(const char *n3, T3 &t3) { printf("%s: ", n3); if constexpr (HF3<T3>) printf("%d ", t3.f3()); if constexpr (HG3<T3>) printf("%d ", t3.g3(7)); if constexpr (HH3<T3>) printf("%d ", t3.h3()); printf("%d\n", (int)sizeof(T3)); }
template <class B3, class D3> void up3(const char *n3, D3 &d3) { if constexpr (__is_convertible_to(D3 *, B3 *)) { B3 *b3 = &d3; printf("%ld ", (long)((char *)b3 - (char *)&d3)); call3<B3>(n3, *b3); if constexpr (__is_polymorphic(B3)) { printf("dc %d %d ", dynamic_cast<D3 *>(b3) == &d3, (int)((char *)dynamic_cast<void *>(b3) - (char *)&d3)); if constexpr (requires { static_cast<D3 *>(b3); }) printf("sc %d", static_cast<D3 *>(b3) == &d3); printf("\n"); } } }
template <class D3> void news3() {}
int go3() {
  { C0_3 o3; printf("\n"); call3("C0", o3); const C0_3 &cr3 = o3; (void)cr3; printf("~ "); } printf("\n");
  { C1_3 o3; printf("\n"); call3("C1", o3); up3<C0_3>("C0 in C1", o3); const C1_3 &cr3 = o3; (void)cr3; printf("~ "); } printf("\n");
  { C2_3 o3; printf("\n"); call3("C2", o3); up3<C0_3>("C0 in C2", o3); up3<C1_3>("C1 in C2", o3); const C2_3 &cr3 = o3; (void)cr3; printf("~ "); } printf("\n");
  { C3_3 o3; printf("\n"); call3("C3", o3); up3<C0_3>("C0 in C3", o3); up3<C1_3>("C1 in C3", o3); up3<C2_3>("C2 in C3", o3); const C3_3 &cr3 = o3; (void)cr3; printf("~ "); } printf("\n");
  { C4_3 o3; printf("\n"); call3("C4", o3); up3<C0_3>("C0 in C4", o3); up3<C1_3>("C1 in C4", o3); const C4_3 &cr3 = o3; (void)cr3; printf("~ "); } printf("\n");
  if constexpr (__is_convertible_to(C1_3 *, C0_3 *)) { C0_3 *p3 = new C1_3; printf("| "); delete p3; printf("\n"); }
  if constexpr (__is_convertible_to(C2_3 *, C1_3 *)) { C1_3 *p3 = new C2_3; printf("| "); delete p3; printf("\n"); }
  if constexpr (__is_convertible_to(C3_3 *, C1_3 *)) { C1_3 *p3 = new C3_3; printf("| "); delete p3; printf("\n"); }
  if constexpr (__is_convertible_to(C4_3 *, C0_3 *)) { C0_3 *p3 = new C4_3; printf("| "); delete p3; printf("\n"); } return 0; }
template <class T4> concept HF4 = requires(T4 &t4) { t4.f4(); }; template <class T4> concept HG4 = requires(const T4 &t4) { t4.g4(); }; template <class T4> concept HH4 = requires(T4 &t4) { t4.h4(); };
template <class B4, class D4> void in4(D4 *d4) { if constexpr (__is_convertible_to(D4 *, B4 *)) { B4 *b4 = d4; if constexpr (HF4<B4>) printf("%d ", b4->f4()); if constexpr (HG4<B4>) printf("%d ", b4->g4(7)); if constexpr (HH4<B4>) printf("%d ", b4->h4()); } }
struct C0_4 { int c0_x4 = 10; virtual int f4(int a4 = 0) { printf("C0::f(%d) ", c0_x4); return 2; } virtual ~C0_4() { printf("~C0 "); in4<C0_4>(this); } C0_4() { printf("C0 "); in4<C0_4>(this); } };
struct C1_4 { int c1_x4 = 11; ~C1_4() { printf("~C1 "); } C1_4() { printf("C1 "); in4<C1_4>(this); } };
struct C2_4 { int c2_x4 = 12; int f4(int a4 = 2) { printf("C2::f(%d) ", c2_x4); return 22; } virtual ~C2_4() { printf("~C2 "); } C2_4() { printf("C2 "); } };
struct C3_4 : virtual C1_4 { int c3_x4 = 13; int f4(int a4 = 3) { printf("C3::f(%d) ", c3_x4); return 32; } virtual int g4(int a4 = 3) const { printf("C3::g(%d) ", c3_x4); return 33; } int h4(int a4 = 3) { printf("C3::h(%d) ", c3_x4); return 34; } virtual ~C3_4() { printf("~C3 "); } C3_4() { printf("C3 "); in4<C1_4>(this); in4<C3_4>(this); } };
struct C4_4 : C2_4, C3_4 { int c4_x4 = 14; int f4(int a4 = 4) { printf("C4::f(%d) ", c4_x4); return 42; } virtual ~C4_4() { printf("~C4 "); } C4_4() { printf("C4 "); in4<C1_4>(this); in4<C2_4>(this); in4<C3_4>(this); in4<C4_4>(this); } };
struct C5_4 : virtual C2_4 { int c5_x4 = 15; virtual int g4(int a4 = 5) const { printf("C5::g(%d) ", c5_x4); return 53; } virtual int h4(int a4 = 5) { printf("C5::h(%d) ", c5_x4); return 54; } virtual ~C5_4() { printf("~C5 "); } C5_4() { printf("C5 "); } };
struct C6_4 { int c6_x4 = 16; int g4(int a4 = 6) const { printf("C6::g(%d) ", c6_x4); return 63; } ~C6_4() { printf("~C6 "); } C6_4() { printf("C6 "); } };
template <class T4> void call4(const char *n4, T4 &t4) { printf("%s: ", n4); if constexpr (HF4<T4>) printf("%d ", t4.f4()); if constexpr (HG4<T4>) printf("%d ", t4.g4(7)); if constexpr (HH4<T4>) printf("%d ", t4.h4()); printf("%d\n", (int)sizeof(T4)); }
template <class B4, class D4> void up4(const char *n4, D4 &d4) { if constexpr (__is_convertible_to(D4 *, B4 *)) { B4 *b4 = &d4; printf("%ld ", (long)((char *)b4 - (char *)&d4)); call4<B4>(n4, *b4); if constexpr (__is_polymorphic(B4)) { printf("dc %d %d ", dynamic_cast<D4 *>(b4) == &d4, (int)((char *)dynamic_cast<void *>(b4) - (char *)&d4)); if constexpr (requires { static_cast<D4 *>(b4); }) printf("sc %d", static_cast<D4 *>(b4) == &d4); printf("\n"); } } }
template <class D4> void news4() {}
int go4() {
  { C0_4 o4; printf("\n"); call4("C0", o4); const C0_4 &cr4 = o4; (void)cr4; printf("~ "); } printf("\n");
  { C1_4 o4; printf("\n"); call4("C1", o4); const C1_4 &cr4 = o4; (void)cr4; printf("~ "); } printf("\n");
  { C2_4 o4; printf("\n"); call4("C2", o4); const C2_4 &cr4 = o4; (void)cr4; printf("~ "); } printf("\n");
  { C3_4 o4; printf("\n"); call4("C3", o4); up4<C1_4>("C1 in C3", o4); const C3_4 &cr4 = o4; (void)cr4; printf("~ "); } printf("\n");
  { C4_4 o4; printf("\n"); call4("C4", o4); up4<C1_4>("C1 in C4", o4); up4<C2_4>("C2 in C4", o4); up4<C3_4>("C3 in C4", o4); const C4_4 &cr4 = o4; (void)cr4; printf("~ "); } printf("\n");
  { C5_4 o4; printf("\n"); call4("C5", o4); up4<C2_4>("C2 in C5", o4); const C5_4 &cr4 = o4; (void)cr4; printf("~ "); } printf("\n");
  { C6_4 o4; printf("\n"); call4("C6", o4); const C6_4 &cr4 = o4; (void)cr4; printf("~ "); } printf("\n");
  if constexpr (__is_convertible_to(C4_4 *, C3_4 *)) { C3_4 *p4 = new C4_4; printf("| "); delete p4; printf("\n"); }
  if constexpr (__is_convertible_to(C5_4 *, C2_4 *)) { C2_4 *p4 = new C5_4; printf("| "); delete p4; printf("\n"); } return 0; }
template <class T5> concept HF5 = requires(T5 &t5) { t5.f5(); }; template <class T5> concept HG5 = requires(const T5 &t5) { t5.g5(); }; template <class T5> concept HH5 = requires(T5 &t5) { t5.h5(); };
template <class B5, class D5> void in5(D5 *d5) { if constexpr (__is_convertible_to(D5 *, B5 *)) { B5 *b5 = d5; if constexpr (HF5<B5>) printf("%d ", b5->f5()); if constexpr (HG5<B5>) printf("%d ", b5->g5(7)); if constexpr (HH5<B5>) printf("%d ", b5->h5()); } }
struct C0_5 { int c0_x5 = 10; int h5(int a5 = 0) { printf("C0::h(%d) ", c0_x5); return 4; } virtual ~C0_5() { printf("~C0 "); } C0_5() { printf("C0 "); } };
struct C1_5 : virtual C0_5 { int c1_x5 = 11; int f5(int a5 = 1) { printf("C1::f(%d) ", c1_x5); return 12; } virtual int h5(int a5 = 1) { printf("C1::h(%d) ", c1_x5); return 14; } virtual ~C1_5() { printf("~C1 "); } C1_5() { printf("C1 "); } };
struct C2_5 { int c2_x5 = 12; virtual int f5(int a5 = 2) { printf("C2::f(%d) ", c2_x5); return 22; } virtual ~C2_5() { printf("~C2 "); } C2_5() { printf("C2 "); in5<C2_5>(this); } };
struct C3_5 { int c3_x5 = 13; virtual int f5(int a5 = 3) { printf("C3::f(%d) ", c3_x5); return 32; } virtual int g5(int a5 = 3) const { printf("C3::g(%d) ", c3_x5); return 33; } virtual ~C3_5() { printf("~C3 "); } C3_5() { printf("C3 "); } };
struct C4_5 : virtual C2_5, C1_5 { int c4_x5 = 14; virtual int f5(int a5 = 4) { printf("C4::f(%d) ", c4_x5); return 42; } int h5(int a5 = 4) { printf("C4::h(%d) ", c4_x5); return 44; } virtual ~C4_5() { printf("~C4 "); } C4_5() { printf("C4 "); in5<C0_5>(this); in5<C1_5>(this); in5<C2_5>(this); in5<C4_5>(this); } };
struct C5_5 : virtual C4_5 { int c5_x5 = 15; virtual int g5(int a5 = 5) const { printf("C5::g(%d) ", c5_x5); return 53; } virtual int h5(int a5 = 5) { printf("C5::h(%d) ", c5_x5); return 54; } ~C5_5() { printf("~C5 "); in5<C0_5>(this); in5<C1_5>(this); in5<C2_5>(this); in5<C4_5>(this); in5<C5_5>(this); } C5_5() { printf("C5 "); in5<C0_5>(this); in5<C1_5>(this); in5<C2_5>(this); in5<C4_5>(this); in5<C5_5>(this); } };
template <class T5> void call5(const char *n5, T5 &t5) { printf("%s: ", n5); if constexpr (HF5<T5>) printf("%d ", t5.f5()); if constexpr (HG5<T5>) printf("%d ", t5.g5(7)); if constexpr (HH5<T5>) printf("%d ", t5.h5()); printf("%d\n", (int)sizeof(T5)); }
template <class B5, class D5> void up5(const char *n5, D5 &d5) { if constexpr (__is_convertible_to(D5 *, B5 *)) { B5 *b5 = &d5; printf("%ld ", (long)((char *)b5 - (char *)&d5)); call5<B5>(n5, *b5); if constexpr (__is_polymorphic(B5)) { printf("dc %d %d ", dynamic_cast<D5 *>(b5) == &d5, (int)((char *)dynamic_cast<void *>(b5) - (char *)&d5)); if constexpr (requires { static_cast<D5 *>(b5); }) printf("sc %d", static_cast<D5 *>(b5) == &d5); printf("\n"); } } }
template <class D5> void news5() {}
int go5() {
  { C0_5 o5; printf("\n"); call5("C0", o5); const C0_5 &cr5 = o5; (void)cr5; printf("~ "); } printf("\n");
  { C1_5 o5; printf("\n"); call5("C1", o5); up5<C0_5>("C0 in C1", o5); const C1_5 &cr5 = o5; (void)cr5; printf("~ "); } printf("\n");
  { C2_5 o5; printf("\n"); call5("C2", o5); const C2_5 &cr5 = o5; (void)cr5; printf("~ "); } printf("\n");
  { C3_5 o5; printf("\n"); call5("C3", o5); const C3_5 &cr5 = o5; (void)cr5; printf("~ "); } printf("\n");
  { C4_5 o5; printf("\n"); call5("C4", o5); up5<C0_5>("C0 in C4", o5); up5<C1_5>("C1 in C4", o5); up5<C2_5>("C2 in C4", o5); const C4_5 &cr5 = o5; (void)cr5; printf("~ "); } printf("\n");
  { C5_5 o5; printf("\n"); call5("C5", o5); up5<C0_5>("C0 in C5", o5); up5<C1_5>("C1 in C5", o5); up5<C2_5>("C2 in C5", o5); up5<C4_5>("C4 in C5", o5); const C5_5 &cr5 = o5; (void)cr5; printf("~ "); } printf("\n");
  if constexpr (__is_convertible_to(C1_5 *, C0_5 *)) { C0_5 *p5 = new C1_5; printf("| "); delete p5; printf("\n"); }
  if constexpr (__is_convertible_to(C4_5 *, C1_5 *)) { C1_5 *p5 = new C4_5; printf("| "); delete p5; printf("\n"); }
  if constexpr (__is_convertible_to(C5_5 *, C2_5 *)) { C2_5 *p5 = new C5_5; printf("| "); delete p5; printf("\n"); } return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
}
