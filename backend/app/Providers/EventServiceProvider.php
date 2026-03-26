<?php

namespace App\Providers;

use Illuminate\Foundation\Support\Providers\EventServiceProvider as ServiceProvider;

class EventServiceProvider extends ServiceProvider
{
    protected $listen = [
        \App\Events\UserFollowed::class => [
            \App\Listeners\NotifyUserFollowed::class,
        ],
    ];
}