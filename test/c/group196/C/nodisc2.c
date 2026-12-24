struct [[nodiscard]] S { int a; };
struct [[nodiscard("lost")]] R { int a; };
enum [[nodiscard]] E { A };
typedef struct S TS; struct S mk(void); struct R r1(void); enum E ge(void); TS mt(void); struct S *mp(void); [[nodiscard("fn")]] struct R both(void);
struct S (*fp)(void);
void f(struct S s) { mk(); r1(); ge(); mt(); mp(); both(); fp(); s; (void)mk(); mk(), 1; s.a ? mk() : mk(); (struct S){1}; }
