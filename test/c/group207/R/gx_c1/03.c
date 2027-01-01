static int a = *&(int){1}; int b = (int){3}; int c = *(int[]){4}; int d = (int[]){1, 2}[1]; int *e = &(int){1}; int f = *&*&(int){2}; double g = *&(double){1.5};
