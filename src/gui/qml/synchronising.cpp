#include "synchronising.hpp"

void Synchronising::Replicate () {
    if (!AppContext::Get().sync) {
        qDebug() << "Synchronising::Replicate — sync is disabled: Returning void";
        return;
    }

    AppContext::Get().replicate();
    qDebug() << "Synchronising::Replicate — Success!";
}

void Synchronising::Quit () {
    AppContext::Get().saveAQuit();
    qDebug() << "Synchronising::Quit — Success!";
}