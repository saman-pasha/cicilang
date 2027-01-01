#include <string.h>
#include <stdlib.h>
#include <wchar.h>
struct q { int z; };
void f(char *s, struct q q, struct q *p) { strchr(3, 'a'); strrchr(s, p); memchr(1, 2, 3); strpbrk(1, 2); strstr(4, s); rindex(3, 4); wcschr(1, 2); wmemchr(3, 4, 5); strchrnul(3, 4); basename(3); strcasestr(1, 2); bsearch(1, 2, 3, 4, 5); atoi(3); strtol(3, 4, 5); qsort(3, 4, 5, 6); wcslen(s); strerror(p); strdup(3); strndup(s, p); mempcpy(1, 2, 3); }
