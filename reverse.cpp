// reverse.cpp — C++17 in-place reversal
extern "C" void reverse(long* a, long n) {
    long i = 0, j = n - 1;
    while (i < j) {
        long tmp = a[i];
        a[i] = a[j];
        a[j] = tmp;
        ++i;
        --j;
    }
}
