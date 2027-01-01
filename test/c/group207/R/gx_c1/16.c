int *p = *&(int *){0}; static int y; int *r = *&(int *){&y}; const char *s = *&(const char *){"ab"}; char c = (const char[]){"ab"}[1]; int d = (const int[]){1, 2}[1]; int e = *(const int[]){4};
