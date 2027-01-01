#include "fmttd3t.h"
void f1(const gchar *fmt, ...) FMT(1, 2);
void f2(int a, const gchar *fmt, ...) __attribute__((format(printf, 2, 3)));
void f3(cstr fmt, ...) FMT(1, 2);
const gchar *f4(const gchar *msg) __attribute__((format_arg(1)));
