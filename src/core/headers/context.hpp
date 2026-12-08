#pragma once
#include "config.hpp"
#include "merge.hpp"

class AppContext {
public:
    static AppContext& Get() {
        static AppContext instance;
        return instance;
    }
    AppContext(const AppContext&) = delete;
    AppContext& operator=(const AppContext&) = delete;

    // Config
    Config conf;

    fs::path directory = conf.homeDir() / ".local" / "share" / "reim-pass";
    bool sync;
    bool syncTemp;
    std::string e2ePass = "";
    bool copyPassword;
    int copySeconds;
    bool showPassword;
    int genPassLenght;
    std::string theme;

    // Everything else (idfk how to cathegorise)
    std::string passphrase;
    sqlite3* data = nullptr; // Set in the run() or main() to display the potential error.

    bool firstRun = false;

    void initApp ();
    void replicate ();
    void saveAQuit ();
private:
    AppContext() = default;
};