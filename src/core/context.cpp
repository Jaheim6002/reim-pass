#include "headers/context.hpp"

void AppContext::initApp () {
    conf.loadConfig(
        &directory, 
        &sync, 
        &e2ePass, 
        &copyPassword, 
        &copySeconds, 
        &showPassword, 
        &genPassLenght
    );

    if (sync) {
        Merging merg;
        merg.Sync(directory, e2ePass);
    }
}

void AppContext::replicate () {
    Merging merg;
    fs::path dbPath = directory / "logindata.db";

    sqlite3_close(data);
    merg.Sync(directory, e2ePass);
    sqlite3_open(dbPath.string().c_str(), &data);
}