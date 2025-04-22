<?php

include(dirname(__FILE__) . '/../../config/config.inc.php');
include(dirname(__FILE__) . '/../../header.php');
include(dirname(__FILE__) . '/duitkupop.php');

$context = Context::getContext();
$cart = $context->cart;
$duitkupop = Module::getInstanceByName('duitkupop');

if ($cart->id_customer == 0 or $cart->id_address_delivery == 0 or $cart->id_address_invoice == 0 or !$duitkupop->active)
    Tools::redirect('index.php?controller=order&step=1');

// Check that this payment option is still available in case the customer changed his address just before the end of the checkout process
$authorized = false;
foreach (Module::getPaymentModules() as $module)
    if ($module['name'] == 'duitkupop') {
        $authorized = true;
        break;
    }
if (!$authorized)
    die($duitkupop->l('This payment method is not available.', 'validation'));

$customer = new Customer((int) $cart->id_customer);

if (!Validate::isLoadedObject($customer))
    Tools::redirect('index.php?controller=order&step=1');

$currency = $context->currency;
$total = (float) ($cart->getOrderTotal(true, Cart::BOTH));

$duitkupop->validateOrder($cart->id, Configuration::get('PS_OS_PAYMENT'), $total, $duitkupop->displayName, NULL, array(), (int) $currency->id, false, $customer->secure_key);

$order = new Order($duitkupop->currentOrder);
Tools::redirect('index.php?controller=order-confirmation&id_cart=' . $cart->id . '&id_module=' . $duitkupop->id . '&id_order=' . $duitkupop->currentOrder . '&key=' . $customer->secure_key);
