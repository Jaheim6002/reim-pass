#pragma once
#include <QObject>
#include <QtQml/qqmlregistration.h>
#include <qdebug.h>
#include "../headers/common.hpp"

class Settings : public QObject {
    Q_OBJECT

    Q_PROPERTY(bool sync READ sync WRITE set_sync NOTIFY syncChanged)
    Q_PROPERTY(QString e2ePass READ e2ePass WRITE set_e2e NOTIFY e2eChanged)
    Q_PROPERTY(bool copyPassword READ copyPassword WRITE set_copy NOTIFY copyChanged)
    Q_PROPERTY(int copySeconds READ copySeconds WRITE set_seconds NOTIFY secChanged)
    Q_PROPERTY(bool showPassword READ showPassword WRITE set_show NOTIFY showChanged)
    Q_PROPERTY(int genPassLength READ genPassLength WRITE set_length NOTIFY lengthChanged)
    Q_PROPERTY(QString theme READ theme WRITE set_theme NOTIFY themeChanged)

    QML_ELEMENT

public:
    bool sync () {
        return m_sync;
    }

    QString e2ePass () {
        return m_e2ePass;
    }

    bool copyPassword () {
        return m_copyPassword;
    }

    int copySeconds () {
        return m_copySeconds;
    }

    bool showPassword () {
        return m_showPassword;
    }

    int genPassLength () {
        return m_genPassLenght;
    }

    QString theme () {
        return m_theme;
    }

public slots:
    void set_sync (bool value);
    void set_e2e (QString value);
    void set_copy (bool value);
    void set_seconds (int value);
    void set_show (bool value);
    void set_length (int value);
    void set_theme (QString value);
signals:
    void syncChanged();
    void e2eChanged();
    void copyChanged();
    void secChanged();
    void showChanged();
    void lengthChanged();
    void themeChanged();
private:
    bool m_sync = AppContext::Get().syncTemp;
    QString m_e2ePass = QString::fromStdString(AppContext::Get().e2ePass);
    bool m_copyPassword = AppContext::Get().copyPassword;
    int m_copySeconds = AppContext::Get().copySeconds;
    bool m_showPassword = AppContext::Get().showPassword;
    int m_genPassLenght = AppContext::Get().genPassLenght;
    QString m_theme = QString::fromStdString(AppContext::Get().theme);
};