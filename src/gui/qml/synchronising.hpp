#pragma once
#include <QObject>
#include <QtQml/qqmlregistration.h>
#include <qdebug.h>
#include <qtmetamacros.h>
#include "../headers/common.hpp"

class Synchronising : public QObject {
    Q_OBJECT

    Q_PROPERTY(bool enabled READ enabled CONSTANT)

    QML_ELEMENT

public:
    bool enabled() {
        return m_syncenabled;
    }

    Q_INVOKABLE void Replicate ();
    Q_INVOKABLE void Quit ();

private:
    bool m_syncenabled = AppContext::Get().sync;
};