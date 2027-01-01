typedef __SIZE_TYPE__ size_t;
struct S { char a[4]; int n; char b[8]; };
struct S s; struct S *ps = &s;
char g8[8];
void f(char *d) {
    __builtin___sprintf_chk(s.a, 0, __builtin_object_size(s.a, 1), "abcd");
    __builtin___sprintf_chk(ps->a, 0, __builtin_object_size(ps->a, 1), "abcd");
    __builtin___sprintf_chk(s.a, 0, __builtin_object_size(s.a, 0), "abcd");
    __builtin___sprintf_chk(ps->a, 0, __builtin_object_size(ps->a, 0), "abcd");
    __builtin___sprintf_chk(&s.b[5], 0, __builtin_object_size(&s.b[5], 1), "abc");
    __builtin___sprintf_chk(s.b + 6, 0, __builtin_object_size(s.b + 6, 1), "abc");
    __builtin___sprintf_chk(g8, 0, __builtin_object_size(g8, 1), "abcdefgh");
    __builtin___sprintf_chk(d, 0, __builtin_object_size(d, 1), "abcdefgh");
    __builtin___strcpy_chk(ps->a, "abcd", __builtin_object_size(ps->a, 1));
    __builtin___memcpy_chk(ps->a, "abcdefg", 8, __builtin_object_size(ps->a, 0));
    __builtin___memcpy_chk(s.a, "abcdefg", 8, __builtin_object_size(s.a, 1));
    __builtin___memset_chk(ps->b, 0, 9, __builtin_object_size(ps->b, 1));
    __builtin___sprintf_chk(ps->b, 0, __builtin_object_size(ps->b, 3), "abcdefghi");
}
int main(void) { return 0; }
