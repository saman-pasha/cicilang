[[nodiscard]] typedef int T1; typedef int T2 [[nodiscard]]; struct [[nodiscard]] S { [[nodiscard]] int m; }; enum [[nodiscard]] E { e [[nodiscard]] };
[[nodiscard("x")]] int o; [[deprecated]] struct Q { int a; }; [[noreturn]] typedef void F(void); [[noreturn("x")]] void ff(void); [[nodiscard(1)]] int g(void); [[deprecated("a", "b")]] int h(void);
[[maybe_unused("x")]] int k; [[fallthrough]] int m; [[__nodiscard__]] int n; [[__noreturn__]] int nr; void lab(void) { [[noreturn]] l1: ; [[gnu::cold]] l2: ; [[deprecated]] l3:; }
[[unsequenced]] int us; [[reproducible]] int us2; int us3(void) [[unsequenced]]; int us4 [[unsequenced]];
