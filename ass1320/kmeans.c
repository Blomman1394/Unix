#include <stdio.h>
#include <stdlib.h>
#include <math.h>

typedef struct {
    double features[2];
    int cluster;
} Point;

typedef struct {
    double *center;    // Center coordinates
    int num_points;    // Number of points in cluster
} Cluster;

/**
 * Calculate Euclidean distance between two points
 * @param a First point coordinates
 * @param b Second point coordinates
 * @param dim Number of dimensions
 * @return Euclidean distance between points
 */
double calculate_distance(double *a, double *b, int dim) {
    if (!a || !b || dim <= 0) return -1;  // Error checking
    
    double distance = 0;
    for (int i = 0; i < dim; i++) {
        distance += pow(a[i] - b[i], 2);
    }
    return sqrt(distance);
}

/**
 * Implements K-means clustering algorithm
 * @param points Array of data points
 * @param n_points Number of points
 * @param k Number of clusters
 * @param dimensions Number of dimensions
 * @param max_iter Maximum iterations
 * @return 0 on success, -1 on failure
 */
int kmeans(Point *points, int n_points, int k, int dimensions, int max_iter) {
    // Input validation
    if (!points || n_points <= 0 || k <= 0 || k > n_points || dimensions <= 0 || max_iter <= 0) {
        fprintf(stderr, "Invalid input parameters to kmeans function\n");
        return -1;
    }

    // Initialize k random centroids
    Cluster *clusters = malloc(k * sizeof(Cluster));
    if (!clusters) {
        fprintf(stderr, "Failed to allocate memory for clusters\n");
        return -1;
    }
    
    // Initialize clusters
    for (int i = 0; i < k; i++) {
        clusters[i].center = malloc(dimensions * sizeof(double));
        if (!clusters[i].center) {
            // Clean up previously allocated memory
            for (int j = 0; j < i; j++) {
                free(clusters[j].center);
            }
            free(clusters);
            fprintf(stderr, "Failed to allocate memory for cluster centers\n");
            return -1;
        }
        
        clusters[i].num_points = 0;
        
        // Initialize with random points from dataset
        int random_point = rand() % n_points;
        for (int d = 0; d < dimensions; d++) {
            clusters[i].center[d] = points[random_point].features[d];
        }
    }
    
    // Main clustering loop
    int iter = 0;
    int changed;
    do {
        changed = 0;
        
        // Assignment step
        for (int i = 0; i < n_points; i++) {
            int nearest_cluster = 0;
            double min_dist = INFINITY;
            
            // Find nearest cluster
            for (int j = 0; j < k; j++) {
                double dist = calculate_distance(points[i].features, 
                                              clusters[j].center, 
                                              dimensions);
                if (dist < min_dist) {
                    min_dist = dist;
                    nearest_cluster = j;
                }
            }
            
            if (points[i].cluster != nearest_cluster) {
                points[i].cluster = nearest_cluster;
                changed = 1;
            }
        }
        
        // Update step - recalculate centroids
        for (int i = 0; i < k; i++) {
            // Reset cluster centers
            for (int d = 0; d < dimensions; d++) {
                clusters[i].center[d] = 0;
            }
            clusters[i].num_points = 0;
        }
        
        // Calculate new means
        for (int i = 0; i < n_points; i++) {
            int cluster_id = points[i].cluster;
            clusters[cluster_id].num_points++;
            for (int d = 0; d < dimensions; d++) {
                clusters[cluster_id].center[d] += points[i].features[d];
            }
        }
        
        // Compute new centroids
        for (int i = 0; i < k; i++) {
            if (clusters[i].num_points > 0) {
                for (int d = 0; d < dimensions; d++) {
                    clusters[i].center[d] /= clusters[i].num_points;
                }
            }
        }
        
        iter++;
    } while (changed && iter < max_iter);
    
    // Cleanup
    for (int i = 0; i < k; i++) {
        free(clusters[i].center);
    }
    free(clusters);
    
    return 0;
}