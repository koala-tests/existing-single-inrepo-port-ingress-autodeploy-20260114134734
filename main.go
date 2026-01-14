package main

import (
	"log"
	"net/http"
	"os"

	"github.com/gorilla/mux"
)

// defineFlags contains all the flag definitions, which are called before flag.Parse().
func parseFlags() {
	flag.Parse()
}

func main() {
	log.Printf("Server started.")
	parseFlags()

	router := http.NewServeMux()
	router.HandleFunc("/skyhook", HelloSkyhook)
	srv := &http.Server{
		Addr:    ":8080",
		Handler: router,
	}

	log.Fatal(srv.ListenAndServe())
}

func HelloSkyhook(w http.ResponseWriter, _ *http.Request) {
	w.WriteHeader(http.StatusOK)
	VERSION, err := os.ReadFile("VERSION")
	if err != nil {
		_, _ = w.Write([]byte("Error reading VERSION file (existing-single-inrepo-port-ingress-autodeploy-20260114134734): " + err.Error()))
		return
	}
	_, _ = w.Write([]byte("Hello world! service:existing-single-inrepo-port-ingress-autodeploy-20260114134734 version: " + string(VERSION)))
}
