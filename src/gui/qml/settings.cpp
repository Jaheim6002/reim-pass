#include "settings.hpp"

void Settings::set_sync (bool value) {
    m_sync = value;
    AppContext::Get().syncTemp = m_sync;
    qDebug() << "Settings::set_sync — Success!";
    syncChanged();
}

void Settings::set_e2e (QString value) {
    m_e2ePass = value;
    AppContext::Get().e2ePass = m_e2ePass.toStdString();
    qDebug() << "Settings::set_e2e — Success!";
    e2eChanged();
}

void Settings::set_copy (bool value) {
    m_copyPassword = value;
    AppContext::Get().copyPassword = m_copyPassword;
    qDebug() << "Settings::set_copy — Success!";
    copyChanged();
}

void Settings::set_seconds (int value) {
    m_copySeconds = value;
    AppContext::Get().copySeconds = m_copySeconds;
    qDebug() << "Settings::set_seconds — Success!";
    secChanged();
}

void Settings::set_show (bool value) {
    m_showPassword = value;
    AppContext::Get().showPassword = m_showPassword;
    qDebug() << "Settings::set_show — Success!";
    showChanged();
}

void Settings::set_length (int value) {
    m_genPassLenght = value;
    AppContext::Get().genPassLenght = m_genPassLenght;
    qDebug() << "Settings::set_length — Success!";
    lengthChanged();
}

void Settings::set_theme (QString value) {
    m_theme = value;
    AppContext::Get().theme = m_theme.toStdString();
    qDebug() << "Settings::set_theme — Success!";
    themeChanged();
}
