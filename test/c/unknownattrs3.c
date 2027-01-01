/* A LIST IN A MACRO'S ARGUMENT, IN A FILE WHOSE MACROS WRITE NO ATTRIBUTE, for the driver gate (1.6.167): the file is put in
   place for the call alone -- an argument that its macro drops or makes a string says none, one that it keeps its word with
   the macro's note */
#define IGNORE(x)
#define STR(x) #x
#define WRAP(d) d
IGNORE(__attribute__((unsed))) static int m7;
const char *m8 = STR(__attribute__((unsed)));
WRAP(__attribute__((cold_)) void m4(void);)
IGNORE([[noretrun]]) void m9(void);
__attribute__((noretrun)) void f1(void);
int main(void) { return m7; }
