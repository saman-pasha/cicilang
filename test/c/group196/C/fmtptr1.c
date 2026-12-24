void (*fs)(const char *, ...) __attribute__((format(printf, 1, 2)));
struct S { void (*log)(int, const char *, ...) __attribute__((format(printf, 2, 3)));
};
typedef void (*LF)(const char *, ...) __attribute__((format(printf, 1, 2)));
typedef __attribute__((format(printf, 1, 2))) void LG(const char *, ...);
extern LG lg;
LF lf;
void h(struct S *s, void (*pp)(const char *, ...) __attribute__((format(printf, 1, 2)))) { fs("%d", 1.5);
s->log(1, "%d", 1.5);
lf("%s", 3);
pp("%d", 2.5);
lg("%d", 2.5);
(*fs)("%d", 2.5);
LF l2 = lf;
l2("%d", 2.5);
}
