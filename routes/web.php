<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return new \Illuminate\Http\JsonResponse([
        'success' => true,
        'ppp' => 'lll',
        'a' => 'b',
        'q' => 123,
        'hhhh' => 9999,
    ], 200);
});
