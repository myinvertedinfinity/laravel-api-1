<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return new \Illuminate\Http\JsonResponse([
        'success' => true,
        'ppp' => 'lll',
        'a' => 'b',
        'q' => 123,
        '123' => 43212,
    ], 200);
});
