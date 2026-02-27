package main

import (
    "fmt"
    "net/http"
    "os"
)

func healthCheckHandler(w http.ResponseWriter, r *http.Request) {
    w.Header().Set("Content-Type", "application/json")
    fmt.Fprintln(w, `{"status": "healthy"}`)
}

func main() {
    http.HandleFunc("/health", healthCheckHandler)

    port := os.Getenv("PORT")
    if port == "" {
        port = "8080"
    }

    fmt.Printf("Health check service listening on port %s\n", port)
    if err := http.ListenAndServe(":"+port, nil); err != nil {
        fmt.Printf("Error starting server: %s\n", err)
    }
}