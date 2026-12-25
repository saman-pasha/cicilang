#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <dirent.h>
int w1(void) { perror(); perror("a", 1); getenv(); atoi("a", 2); time(); getpid(1); close(1, 2); opendir(); strdup(); qsort(0, 1); }
int w2(void) { srand(); return rand(3) + fclose() + remove(1, 2) + strlen(); }
