<?php

use CodeIgniter\Router\RouteCollection;

/**
 * @var RouteCollection $routes
 */
$routes->get('/', 'DashboardController::index', ['as' => 'dashboard']);

$routes->group('auth', function($routes) {
    $routes->get('login', 'AuthController::login', ['as' => 'auth.login']);
    $routes->post('login', 'AuthController::login', ['as' => 'auth.login']);
    $routes->get('logout', 'AuthController::logout', ['as' => 'auth.logout']);
    $routes->get('register', 'AuthController::register', ['as' => 'auth.register']);
    $routes->post('register', 'AuthController::register', ['as' => 'auth.register']);
    $routes->get('change-password', 'AuthController::changePassword', ['as' => 'auth.change_password']);
    $routes->post('change-password', 'AuthController::changePassword', ['as' => 'auth.change_password']);
    $routes->get('forgot-password', 'AuthController::forgotPassword', ['as' => 'auth.forgot_password']);
    $routes->post('forgot-password', 'AuthController::forgotPassword', ['as' => 'auth.forgot_password']);
    $routes->get('reset-password/(:any)', 'AuthController::resetPassword/$1', ['as' => 'auth.reset_password']);
    $routes->post('reset-password/(:any)', 'AuthController::resetPassword/$1', ['as' => 'auth.reset_password']);
    $routes->get('captcha/refresh', 'CaptchaController::refresh', ['as' => 'auth.refresh_captcha']);
    $routes->get('captcha/image', 'CaptchaController::image', ['as' => 'auth.fetch_captcha']);
});


$routes->group('documents', ['filter' => 'auth'], function($routes) {
    $routes->get('/', 'DocumentController::index', ['as' => 'document.index']);
    $routes->get('upload/single', 'DocumentController::upload', ['as' => 'document.upload_single']);
    $routes->post('upload/single', 'DocumentController::upload', ['as' => 'document.upload_single']);
    $routes->get('upload/bulk', 'DocumentController::bulkUpload', ['as' => 'document.bulk_upload']);
    $routes->post('upload/bulk', 'DocumentController::bulkUpload', ['as' => 'document.bulk_upload']);
    $routes->get('edit/(:num)', 'DocumentController::edit/$1', ['as' => 'document.edit']);
    $routes->post('update/(:num)', 'DocumentController::update/$1', ['as' => 'document.update']);
    $routes->get('view/(:num)', 'DocumentController::view/$1', ['as' => 'document.view']);
    $routes->get('download/(:num)', 'DocumentController::download/$1', ['as' => 'document.download']);
    $routes->post('delete/(:num)', 'DocumentController::delete/$1', ['as' => 'document.delete']);
    $routes->get('search', 'DocumentController::apiSearch', ['as' => 'document.search']);
    $routes->post('quick-upload', 'DocumentController::quickUpload', ['as' => 'document.quick_upload']);
});

// Categories
$routes->group('categories', ['filter' => 'auth'], function($routes) {
    $routes->get('/', 'CategoryController::index');
    $routes->post('save', 'CategoryController::save');
    $routes->post('delete/(:num)', 'CategoryController::delete/$1');
});

// Dropdown API
$routes->group('api', function($routes) {
    $routes->get('districts/(:num)', 'DropdownController::getDistricts/$1', ['as' => 'api.districts']);
    $routes->get('establishments/(:num)', 'DropdownController::getEstablishments/$1', ['as' => 'api.establishments']);
    $routes->get('courts/(:any)', 'DropdownController::getCourts/$1', ['as' => 'api.courts']);
    $routes->get('categories', 'DropdownController::getCategories', ['as' => 'api.categories']);
    $routes->get('categories/(:num)', 'DropdownController::getCategories/$1', ['as' => 'api.subcategories']);
});