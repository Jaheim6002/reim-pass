#pragma once
#include "common.hpp"
#include "../../core/headers/context.hpp"

class MainProgram : TuiCommon {
public:
    int run();

private:
    struct LoginRow {
        int id;
        std::string site;
        std::string login;
        std::string encPassword;
        std::string last;
    };

    void insertData();
    std::vector<LoginRow> fetchRows(const std::string& filter);
    std::optional<LoginRow> pickRow();
    void selectData();
    void updateData();
    void deleteData();
    void generatePassword();
    void synchronise();
    void printBrowseMenu();
    void printSettingsMenu();
    void printMainMenu();
};