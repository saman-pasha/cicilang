#include <string.h>
#include <stdio.h>
#include <stdlib.h>
#include <wchar.h>
#include <time.h>
#include <iconv.h>
#include <unistd.h>
#include <regex.h>
#include <strings.h>
#include <locale.h>
struct S {int a;} st; char b[9]; wchar_t w[9]; FILE *f; mbstate_t ms; struct tm tm;
void g(void) {
 strlen(b) + st;
 strnlen(b, 3) + st;
 strspn(b, b) + st;
 strcspn(b,b) + st;
 strxfrm(b,b,1) + st;
 fread(b,1,1,f) + st;
 fwrite(b,1,1,f) + st;
 wcslen(w) + st;
 strftime(b,1,b,&tm) + st;
 mbstowcs(w,b,1) + st;
 wcstombs(b,w,1) + st;
 confstr(1,b,1) + st;
 mbrlen(b,1,&ms) + st;
 wcsspn(w,w) + st;
 regerror(1,0,b,1) + st;
 __builtin_strlen(b) + st;
 strlcpy(b,b,1) + st;
 strlcat(b,b,1) + st;
 labs(1L) + st;
 strtol(b,0,1) + st; strtoul(b,0,1) + st; ftell(f) + st; time(0) + st; read(0,b,1) + st; lseek(0,0,0) + st; clock() + st; strcmp(b,b) + st; fread_unlocked(b,1,1,f) + st; malloc_usable_size(b) + st;
}
