#include "headers/context.hpp"

void AppContext::initApp () {
    conf.loadConfig(
        &directory, 
        &sync, 
        &e2ePass, 
        &copyPassword, 
        &copySeconds, 
        &showPassword, 
        &genPassLenght,
        &theme
    );

    syncTemp = sync;

    std::error_code ec;
    if (!fs::exists(directory, ec)) {
        fs::create_directories(directory, ec);
    }
    if (ec) {
        throw;
    }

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

void AppContext::saveAQuit () {
    Merging merg;

    sqlite3_close(data);
    if (sync) {
        merg.Sync(directory, e2ePass);
    }
    conf.saveConfig(directory, syncTemp, e2ePass, copyPassword, copySeconds, showPassword, genPassLenght, theme);
    sodium_memzero(passphrase.data(), passphrase.size());
}