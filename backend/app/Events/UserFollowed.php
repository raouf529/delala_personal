<?php

namespace App\Events;

class UserFollowed
{
    public int $followerId;
    public int $followedId;

    public function __construct(int $followerId, int $followedId)
    {
        $this->followerId = $followerId;
        $this->followedId = $followedId;
    }
}