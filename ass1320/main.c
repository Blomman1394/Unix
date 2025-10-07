#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
#include <time.h>

typedef struct {
    double features[2];
    int cluster;
} Point;

// Function prototypes
int kmeans(Point *points, int n_points, int k, int dimensions, int max_iter);
int count_lines(const char *filename);
Point *read_points(const char *filename, int *n_points);
int write_results(const char *filename, Point *points, int n_points);

int main() {
    // Initialize random seed
    srand(time(NULL));
    
    const char *input_file = "kmeans-data.txt";
    const char *output_file = "kmeans.output.txt";
    int k = 3;
    int max_iter = 100;
    int dimensions = 2;
    
    // Read points from file
    int n_points;
    Point *points = read_points(input_file, &n_points);
    if (!points) {
        fprintf(stderr, "Failed to read input data\n");
        return 1;
    }
    
    // Validate k value
    if (k <= 0 || k > n_points) {
        fprintf(stderr, "Invalid number of clusters (k=%d)\n", k);
        free(points);
        return 1;
    }
    
    // Run K-means
    if (kmeans(points, n_points, k, dimensions, max_iter) != 0) {
        fprintf(stderr, "K-means clustering failed\n");
        free(points);
        return 1;
    }
    
    // Write results
    if (write_results(output_file, points, n_points) != 0) {
        fprintf(stderr, "Failed to write results\n");
        free(points);
        return 1;
    }
    
    printf("Clustering completed successfully. Results written to %s\n", output_file);
    
    free(points);
    return 0;
}

int count_lines(const char *filename) {
    FILE *file = fopen(filename, "r");
    if (!file) {
        perror("Failed to open file for line counting");
        return -1;
    }
    
    int count = 0;
    char ch;
    while ((ch = fgetc(file)) != EOF) {
        if (ch == '\n') count++;
    }
    
    fclose(file);
    return count;
}

Point *read_points(const char *filename, int *n_points) {
    *n_points = count_lines(filename);
    if (*n_points <= 0) return NULL;
    
    Point *points = malloc(*n_points * sizeof(Point));
    if (!points) {
        fprintf(stderr, "Failed to allocate memory for points\n");
        return NULL;
    }
    
    FILE *file = fopen(filename, "r");
    if (!file) {
        perror("Failed to open input file");
        free(points);
        return NULL;
    }
    
    for (int i = 0; i < *n_points; i++) {
        if (fscanf(file, "%lf %lf", &points[i].features[0], &points[i].features[1]) != 2) {
            fprintf(stderr, "Invalid data format in input file\n");
            free(points);
            fclose(file);
            return NULL;
        }
        points[i].cluster = -1; // Initialize cluster assignment
    }
    
    fclose(file);
    return points;
}

int write_results(const char *filename, Point *points, int n_points) {
    FILE *file = fopen(filename, "w");
    if (!file) {
        perror("Failed to open output file");
        return -1; 
    }
    for (int i = 0; i < n_points; i++) {
        fprintf(file, "point: %.2f %.2f cluster: %d\n", points[i].features[0], points[i].features[1], points[i].cluster);
    }
    fclose(file);
    return 0;
}