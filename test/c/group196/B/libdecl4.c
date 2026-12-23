/* ... over the program's own FILE (1.6.196) */
typedef struct my FILE;
int vfprintf(int);
int vfscanf(int);
int fprintf(int);
int fscanf(int);
int fopen(int);
int fwrite(int);
int fread(int);
int setjmp(int);
int g(void) { extern int fprintf(int); return 0; }
