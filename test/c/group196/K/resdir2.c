#include <unwind.h>
#include <stdio.h>
static _Unwind_Reason_Code cb(struct _Unwind_Context *c, void *p) { (void)_Unwind_GetIP(c); ++*(int *)p; return _URC_NO_REASON; }
int main(void) { int n = 0; _Unwind_Backtrace(cb, &n); printf("%d\n", n > 1); return 0; }
