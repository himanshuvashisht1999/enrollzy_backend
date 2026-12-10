<?php

namespace App\Support\Mail;

/** Gmail refused the login (wrong address / app password, or 2-Step Verification off). */
class MailAuthException extends \RuntimeException
{
}
