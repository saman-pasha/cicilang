/* A MACRO THAT WRITES WHAT A TOKEN RULE READS ONLY THROUGH ANOTHER MACRO, AND A BODY WHOSE ONE WORD IS A LITERAL'S, for the
   driver gate (1.6.167): the file's tokens are put in place where a macro that it names holds such a thing six deep, and where a
   body's literal has a word of its own -- no other macro of this file makes the scans read it */
#define INNER const const int
#define OUTER INNER
#define ESC "\q"
OUTER x = 1;
const char *s = ESC;
int main(void) { return x; }
