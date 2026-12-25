/* the calling conventions' keywords, which clang knows in every mode (1.6.218) */
int (__stdcall *fp)(int);
int (__cdecl *fp2)(int);
typedef int (__cdecl *F)(int);
int __cdecl f(int x) { return x; }
struct s { int (__cdecl *m)(int); };
int main(void) { F q = f; int (__cdecl *l)(int) = f; void *p = (int (__cdecl *)(int)) f; return q(1) - l(1); }
int h(int (__cdecl *)(int));

#define WINAPI __stdcall
typedef void (WINAPI *CB)(int);
int WINAPI wm(int x, CB c) { c(x); return x; }
unsigned long (__fastcall *tbl[2])(void *);
int (__thiscall *(*pp)(int))(void);
