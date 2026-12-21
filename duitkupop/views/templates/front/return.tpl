{extends "$layout"}
{block name="content"}
<style>
.flex-container {
	display: flex;
	align-content: center;
	align-items: center;
	justify-content: flex-start;
}

.flex-container > div {
	padding-left: 10px;
}
</style>
<section id="main">
	<header class="page-header">
		<h2>{l s='Order summary' mod='duitkupop'}</h2>
	</header>
	<section id="content" class="page-content page-cms">
		<h3 class="page-subheading">
			<div class="flex-container">
				<div>
					<img src="{$this_path}logo.png" alt="{l s='duitku' mod='duitkupop'}" />
				</div>
				<div>
					{l s='Payment via Duitku' mod='duitkupop'}
				</div>
			</div>
		</h3> <br/>

		<div class="text-xs-center">
			{if ($payment_status == 'success')}
			<p>
				<b><h3 class="alert alert-success"> <i class="material-icons">done</i> {l s='Your payment on '} {$shop_name} {' is succeed'}</h3></b>
			</p>
			<p class="warning">
				{l s='If you have questions, comments or concerns, please contact our' mod='duitkupop'} <a href="{$link->getPageLink('contact', true)}">{l s='expert customer support team. ' mod='duitkupop'}</a><br/><br/>
			</p>
			<a href="{$link->getPageLink('history', true)}" title="{l s='Back to orders'}" class="button-exclusive btn btn-primary">{l s='view order history'}</a>
			{elseif $payment_status == 'pending'}
			<p>
				<b><h3 class="alert alert-info"> <i class="material-icons">schedule</i> {l s='Awaiting your payment' mod='duitkupop'}</h3></b>
			</p>
			<p class="warning">
				{l s='Please complete your payment as instructed before. Check your email for instruction. Thank You!'}
			</p>
			{elseif $payment_status == 'failed'}
			<p>
				<b><h3 class="alert alert-danger">  <i class="material-icons">warning</i> {l s='Payment Failed!' mod='duitkupop'}</h3></b>
			</p>
			<p class="warning">
				{l s='We noticed a problem with your order. Please do re-checkout.
				If you think this is an error, feel free to contact our' mod='duitkupop'} <a href="{$link->getPageLink('contact', true)}">{l s='expert customer support team. ' mod='duitkupop'}</a> <br/><br/>
			</p>
			<a class="btn btn-primary" href="{$link->getPageLink('order', true, NULL, "submitReorder&id_order={$merchantOrderId|default:0|intval}")|escape:'html':'UTF-8'}" title="{l s='Re-Checkout'}"> 
				<i class="material-icons">refresh</i>&nbsp;{l s='Re-Checkout'}</a>

				{/if}
			</div>
		</section>
	</section>
	{/block}
