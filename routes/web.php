<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return new \Illuminate\Http\JsonResponse([
        'success' => true,
        'ppp' => 'lll',
        'a' => 'b',
    ], 200);
});
