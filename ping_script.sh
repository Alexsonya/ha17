#!/bin/bash
target_address="google.com"
max_ping_time_ms=10
max_failures=3
failures=0

trap "echo 'Скрипт остановлен.'; exit 0" SIGINT SIGTERM

while true; do
    if ping -c 1 "$target_address" &> /dev/null; then
        ping_result=$(ping -c 1 "$target_address")
        ping_time=$(echo "$ping_result" | grep -oE 'time=[0-9.]+' | cut -d'=' -f2 | cut -d'.' -f1)

        if [ -n "$ping_time" ] && [ "$ping_time" -gt "$max_ping_time_ms" ]; then
            echo "Пинг $target_address превышает $max_ping_time_ms мс: $ping_time мс."
        fi

        echo "Пинг $target_address успешен: $ping_time мс."
        failures=0
    else
        echo "Пинг $target_address не удался."
        ((failures++))
    fi

    if [ "$failures" -ge "$max_failures" ]; then
        echo "Превышено максимальное количество неудачных попыток. Выход."
        exit 1
    fi

    sleep 1
done
