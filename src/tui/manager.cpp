#include "headers/manager.hpp"
#include <sodium/utils.h>
#include <string>
#include <sys/wait.h>
#include <unistd.h>


int MainProgram::run() {
    printMainMenu();
    return 0;
}

void MainProgram::insertData() {
    clear();
    mvprintw(1, 2, "--=/ REIM-PASS \\=--");

    sqlite3* data = AppContext::Get().data;
    const std::string& passphrase = AppContext::Get().passphrase;

    std::string site = inputRequired(3, "Site");
    std::string login = inputRequired(4, "Login");
    std::string password = input(5, "Password", false);

    if (password == "") {
        password = generatePass(AppContext::Get().genPassLenght);
    }

    password = encryptPassword(password, passphrase);

    bool ok = insertSQL(data, site, login, password);

    if (ok) {
        mvprintw(7, 4, "Login data added!");
    }

    mvprintw(9, 4, "Press any key to continue.");

    getch();
}

std::vector<MainProgram::LoginRow> MainProgram::fetchRows(const std::string& filter) {
    std::vector<LoginRow> rows;

    sqlite3* data = AppContext::Get().data;

    const char* selectQuery =
        "SELECT id, site, login, password, last FROM login_data "
        "WHERE (site LIKE ? OR login LIKE ?) "
        "AND id != ? AND deleted != 1 "
        "ORDER BY site DESC, last ASC;";

    sqlite3_stmt* stmt = nullptr;
    if (sqlite3_prepare_v2(data, selectQuery, -1, &stmt, nullptr) != SQLITE_OK) {
        return rows;
    }

    std::string pattern = "%" + filter + "%";
    sqlite3_bind_text(stmt, 1, pattern.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_text(stmt, 2, pattern.c_str(), -1, SQLITE_TRANSIENT);
    sqlite3_bind_int(stmt, 3, kVerifierId);   // hide the verifier row

    while (sqlite3_step(stmt) == SQLITE_ROW) {
        LoginRow r;
        r.id    = sqlite3_column_int(stmt, 0);
        r.site  = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 1));
        r.login = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 2));

        const void* blob = sqlite3_column_blob(stmt, 3);
        int len = sqlite3_column_bytes(stmt, 3);
        r.encPassword.assign(static_cast<const char*>(blob), len);
        r.last = reinterpret_cast<const char*>(sqlite3_column_text(stmt, 4));

        rows.push_back(std::move(r));
    }
    sqlite3_finalize(stmt);
    return rows;
}

std::optional<MainProgram::LoginRow> MainProgram::pickRow() {
    clear();
    mvprintw(1, 2, "--=/ REIM-PASS \\=--");
    std::string filter = input(3, "Search (empty = all)");

    std::vector<LoginRow> rows = fetchRows(filter);

    std::vector<std::string> menu;
    for (const auto& r : rows) {
        menu.push_back(r.site + "  |  " + r.login + "  |  " + r.last);
    }
    menu.push_back("> Back");

    int sel = 0;
    printMenu(menu, sel);

    if (sel == (int)rows.size()) {
        return std::nullopt;
    }

    return std::move(rows[sel]);
}

void MainProgram::selectData() {
    auto picked = pickRow();
    if (!picked) {
        return;
    }
    const LoginRow& row = *picked;

    const std::string& passphrase = AppContext::Get().passphrase;
    bool copy = AppContext::Get().copyPassword;
    int copySec = AppContext::Get().copySeconds;
    bool show = AppContext::Get().showPassword;

    std::string plain;
    clear();
    mvprintw(1, 2, "--=/ REIM-PASS \\=--");
    mvprintw(3, 4, "Site:     %s", row.site.c_str());
    mvprintw(4, 4, "Login:    %s", row.login.c_str());

    if (decryptPassword(row.encPassword, passphrase, plain)) {
        if (show) {
            mvprintw(5, 4, "Password: %s", plain.c_str());
        }
        if (copy) {
            if (copyToClipboard(plain, copySec)) {
                mvprintw(show ? 6 : 5, 4, "Copied to clipboard (cleared after %d s)", copySec);
            } else {
                mvprintw(6, 4, "Couldn't find clipboard");
            }
        }
    } else {
        mvprintw(5, 4, "Wrong passphrase / corrupted data");
    }

    mvprintw(7, 4, "Press any key to continue.");

    getch();

    // Wipe the plaintext only after it has been displayed
    sodium_memzero(plain.data(), plain.size());
}

void MainProgram::updateData() {
    auto picked = pickRow();
    if (!picked) {
        return;
    }
    const LoginRow& row = *picked;

    sqlite3* data = AppContext::Get().data;
    const std::string& passphrase = AppContext::Get().passphrase;

    std::string plain;
    clear();

    std::string site = input(3, "Site (Leave empty to not change)");
    std::string login = input(4, "Login (Leave empty to not change)");
    std::string password = input(5, "Password (Leave empty to not change)", false);

    if (site == "") {
        site = row.site;
    }
    if (login == "") {
        login = row.login;
    }
    if (password == "") {
        // decryptPassword returns bool; the decrypted text lands in `plain`
        if (!decryptPassword(row.encPassword, passphrase, plain)) {
            clear();
            mvprintw(1, 2, "--=/ REIM-PASS \\=--");
            mvprintw(3, 4, "Wrong passphrase / corrupted data");
            mvprintw(5, 4, "Press any key to continue.");
            getch();
            return;
        }
        password = plain;
    }

    std::string encrypted = encryptPassword(password, passphrase);

    bool ok = updateSQL(data, row.id, site, login, encrypted);

    if (ok) {
        mvprintw(7, 4, "Login data updated!");
    }

    sodium_memzero(plain.data(), plain.size());
    sodium_memzero(password.data(), password.size());

    mvprintw(9, 4, "Press any key to continue.");

    getch();
}

void MainProgram::deleteData() {
    auto picked = pickRow();
    if (!picked) {
        return;
    }
    const LoginRow& row = *picked;

    sqlite3* data = AppContext::Get().data;
    const std::string& passphrase = AppContext::Get().passphrase;

    std::string plain;

    // The passphrase is verified by decrypting the entry before allowing deletion
    if (decryptPassword(row.encPassword, passphrase, plain)) {

        clear();
        mvprintw(1, 2, "--=/ REIM-PASS \\=--");
        std::string in = input(3, "Are you sure? Login data will be permamently deleted (y/N)");

        if (in != "y" && in != "Y") {
            sodium_memzero(plain.data(), plain.size());
            return;
        }

        bool ok = deleteSQL(data, row.id);

        clear();
        mvprintw(1, 2, "--=/ REIM-PASS \\=--");

        if (ok) {
            mvprintw(3, 4, "Deleted %s login data", row.site.c_str());
        }

    } else {
        clear();
        mvprintw(1, 2, "--=/ REIM-PASS \\=--");
        mvprintw(5, 4, "Wrong passphrase / corrupted data");
    }

    sodium_memzero(plain.data(), plain.size());

    mvprintw(7, 4, "Press any key to continue.");

    getch();
}

void MainProgram::generatePassword() {
    std::string password = generatePass(AppContext::Get().genPassLenght);

    clear();
    mvprintw(1, 2, "--=/ REIM-PASS \\=--");

    bool copy = AppContext::Get().copyPassword;
    int copySec = AppContext::Get().copySeconds;
    bool show = AppContext::Get().showPassword;

    mvprintw(3, 4, "Password generated:");
    if (show) {
        mvprintw(5, 4, "Password: %s", password.c_str());
    }
    if (copy) {
        if (copyToClipboard(password, copySec)) {
            mvprintw(show ? 6 : 5, 4, "Copied to clipboard (cleared after %d s)", copySec);
        } else {
            mvprintw(show ? 6 : 5, 4, "Couldn't find clipboard");
        }
    }
    mvprintw(7, 4, "Press any key to continue.");

    getch();

    sodium_memzero(password.data(), password.size());
}

void MainProgram::synchronise() {
    clear();
    mvprintw(1, 2, "--=/ REIM-PASS \\=--");

    if (!AppContext::Get().sync) {
        mvprintw(3, 4, "Synchronisation is turned off");

        mvprintw(5, 4, "If you turned it on during this session, restart Reim Pass");
        mvprintw(6, 4, "The program needs to restart for this option");
        mvprintw(8, 4, "Press any key to continue.");

        getch();
        return;
    }

    AppContext::Get().replicate();
    mvprintw(3, 4, "Synchronisation completed!");

    mvprintw(7, 4, "Press any key to continue.");

    getch();
}

void MainProgram::printBrowseMenu() {
    std::vector<std::string> browseMenu = {
        "> Browse login data",
        "> Update login data",
        "> Delete login data",
        "> Back"
    };
    int selected = 0;

    clear();
    printMenu(browseMenu, selected);

    switch (selected) {
        case 0:
            selectData();
            break;
        case 1:
            updateData();
            break;
        case 2:
            deleteData();
            break;
        case 3:
            return;
    }
}

void MainProgram::printSettingsMenu() {
    std::vector<std::string> browseMenu {};
    int selected = 0;


    while (true) {
        browseMenu = {
            std::string("Synchronisation: ") + (AppContext::Get().syncTemp ? "On" : "Off"),
            std::string("Sync E2E Encryption: ") + (AppContext::Get().e2ePass),
            std::string("Copy to clipboard: ") + (AppContext::Get().copyPassword ? "On" : "Off"),
            std::string("Copy without showing: ") + (AppContext::Get().showPassword ? "Off" : "On"),
            std::string("Clear clipboard after: ") + std::to_string(AppContext::Get().copySeconds) + ("s"),
            std::string("Generated passwords length: ") + std::to_string(AppContext::Get().genPassLenght),
            "> Back"
        };

        clear();
        printMenu(browseMenu, selected);

        switch (selected) {
            case 0:
                AppContext::Get().syncTemp = !AppContext::Get().syncTemp;
                break;
            case 1:
                clear();
                AppContext::Get().e2ePass = inputRequired(3, "Sync E2E Encryption: ");
                getch();
                break;
            case 2:
                AppContext::Get().copyPassword = !AppContext::Get().copyPassword;
                break;
            case 3:
                AppContext::Get().showPassword = !AppContext::Get().showPassword;
                break;
            case 4:
                clear();
                AppContext::Get().copySeconds = std::stoi(inputRequired(3, "Clear clipboard after: "));
                getch();
                break;
            case 5:
                clear();
                AppContext::Get().genPassLenght = std::stoi(inputRequired(3, "Generated passwords length: "));
                getch();
                break;
            case 6:
                return;
        }
    }
}

void MainProgram::printMainMenu() {
    std::vector<std::string> mainMenu = {
        "> Add login data",
        "> Browse login data",
        "> Generate secure password",
        "> Settings",
        "> Synchronise",
        "> Close"
    };

    while (true) {
        int selected = 0;

        clear();
        printMenu(mainMenu, selected);

        switch (selected) {
            case 0:
                insertData();
                break;
            case 1:
                printBrowseMenu();
                break;
            case 2:
                generatePassword();
                break;
            case 3:
                printSettingsMenu();
                break;
            case 4:
                synchronise();
                break;
            case 5:
                return;
        }
    }
}