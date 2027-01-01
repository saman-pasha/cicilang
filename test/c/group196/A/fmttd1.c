/* a format whose type is a typedef of char, glib's gchar (1.6.218, dr_uattr_tdptee/2) */
typedef char gchar; typedef unsigned char guchar; typedef int gint; typedef struct s S; typedef gchar gc2; typedef const gchar kch; typedef void V;
void f1(const gchar *fmt, ...) __attribute__((format(printf, 1, 2)));
void f2(const guchar *fmt, ...) __attribute__((format(printf, 1, 2)));
void f3(const gint *fmt, ...) __attribute__((format(printf, 1, 2)));
void f4(S *fmt, ...) __attribute__((format(printf, 1, 2)));
void f5(gc2 *restrict fmt, ...) __attribute__((format(printf, 1, 2)));
void f6(kch *, ...) __attribute__((format(printf, 1, 2)));
void f7(gchar **fmt, ...) __attribute__((format(printf, 1, 2)));
void f8(V *fmt, ...) __attribute__((format(printf, 1, 2)));
const gchar *g1(const gchar *m) __attribute__((format_arg(1)));
gint *g2(const gchar *m) __attribute__((format_arg(1)));
kch *g3(gint *m) __attribute__((format_arg(1)));
void f9(gchar fmt[], ...) __attribute__((format(printf, 1, 2)));
void f10(const gchar *fmt, int n, ...) __attribute__((format(scanf, 1, 3)));
void (*p1)(const gchar *fmt, ...) __attribute__((format(printf, 1, 2)));
struct M { void (*m)(int, const gchar *fmt, ...) __attribute__((format(printf, 2, 3))); };
int main(void) { f1("%d\n", 1L); p1("%d\n", 1L); return 0; }
