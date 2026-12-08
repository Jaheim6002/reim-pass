#include "headers/all.hpp"
#include <pwd.h>
#include <unistd.h>

class StartProgram : TuiCommon {
    public:

        int run() {
            initscr();
            cbreak();
            noecho();
            keypad(stdscr, TRUE);
            curs_set(0);

            if (sodium_init() < 0) {
                clear();
                mvprintw(1, 2, "Libsodium initialization failed");
                getch();
                return 1;
            }
            
            AppContext::Get().initApp();
            fs::path directory = AppContext::Get().directory;

            fs::path dbPath = directory / "logindata.db";
            AppContext::Get().firstRun = !fs::exists(dbPath);

            if (sqlite3_open(dbPath.string().c_str(), &AppContext::Get().data) != SQLITE_OK) {
                sqlite3_close(AppContext::Get().data);
                return 1;
            }

            if(AppContext::Get().firstRun) {
                const char* loginDataTable =
                    "CREATE TABLE IF NOT EXISTS login_data ("
                        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
                        "uid TEXT NOT NULL UNIQUE,"
                        "site TEXT NOT NULL,"
                        "login TEXT NOT NULL,"
                        "password BLOB NOT NULL,"
                        "last TEXT NOT NULL DEFAULT (strftime('%Y-%m-%d %H:%M','now')),"
                        "deleted INTEGER NOT NULL DEFAULT 0"
                    ");";

                char* error = nullptr;
                if (sqlite3_exec(AppContext::Get().data, loginDataTable, nullptr, nullptr, &error) != SQLITE_OK) {
                    sqlite3_free(error);
                    sqlite3_close(AppContext::Get().data);
                    return 1;
                }
                AppContext::Get().passphrase = SignUp();
            } 
            std::optional<std::string> enc = selectPassword(AppContext::Get().data, kVerifierId);
            AppContext::Get().firstRun = !enc;
            
            if (AppContext::Get().firstRun) {
                AppContext::Get().passphrase = SignUp();
            } else {
                AppContext::Get().passphrase = LogIn();
            }
            

            if (AppContext::Get().passphrase.empty()) {
                endwin();
                sqlite3_close(AppContext::Get().data);
                return 1;
            }

            MainProgram mp;
            mp.run();
            
            if (AppContext::Get().sync) {
                AppContext::Get().saveAQuit();
            }
            endwin();
            return 0;
        }

    private:
    
        static constexpr const char* kVerifierText = "reimpass-verifier";

        std::string SignUp () {
            sqlite3* data = AppContext::Get().data;

            std::string passphrase;
            std::string passphrase2;

            while (true) {
                clear();
                mvprintw(1, 2, "--=/ REIM-PASS \\=--");
                passphrase = inputRequired(3, "Enter Passphrase", false);
                passphrase2 = inputRequired(4, "Enter once again", false);

                if (passphrase == passphrase2) {
                    break;
                }
                mvprintw(2, 4, "Passphrases are not the same (press Enter to try once again)");
                getch();
            }

            // Only an encrypted verifier is stored, never the passphrase itself
            std::string verifier = encryptPassword(kVerifierText, passphrase);

            if (!insertSQL(data, "reimpass", "reimpass.user", verifier)) {
                return "";
            }
            return passphrase;
        }

        std::string LogIn () {
            sqlite3* data = AppContext::Get().data;

            std::optional<std::string> enc = selectPassword(data, kVerifierId);
            if (!enc) {
                return "";
            }

            for (int attempt = 0; attempt < 3; attempt++) {
                clear();
                mvprintw(1, 2, "--=/ REIM-PASS \\=--");
                std::string passphrase = inputRequired(3, "Enter Passphrase", false);

                std::string check;
                if (decryptPassword(*enc, passphrase, check)) {
                    return passphrase;
                }

                mvprintw(2, 4, "Wrong Passphrase (press Enter to try again)");
                getch();
            }
            return "";
        }
};

int main () {
    StartProgram app;
    return app.run();
}