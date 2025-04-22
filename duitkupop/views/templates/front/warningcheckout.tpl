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
    <div class="flex-container">
      <div>
        <img src="{$this_path}logo.png" alt="{l s='duitku' mod='duitkupop'}" />
      </div>
      <div>
        <h1>{l s='Duitku Payment' mod='duitkupop'}</h1>
      </div>
    </div>
  </header>
  <section id="content" class="page-content page-cms">
    <div class="block_newsletter">
      {if $messageWarning eq "Minimum Payment 10000"}
      <p id='hint-word'>Minimum Payment Rp.10000, Your amount payment is Rp.{$messageAmount}</p>
      {else}
      <p id='hint-word'>{$messageWarning}</p>
      {/if}
    </div>
    <a href="{$shop_url}" id='shop-button' title="{l s='Do Shopping!'}" class="btn btn-info"> &nbsp; {l s='Continue Shopping..'} </a>
  </section>
</section>

{/block}
